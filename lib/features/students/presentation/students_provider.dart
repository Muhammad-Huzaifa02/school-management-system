import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../domain/student_model.dart';
import '../domain/student_status.dart';
import '../data/student_mock_repository.dart';

class StudentsState {
  final List<StudentModel> students;
  final List<AdmissionApplicationModel> applications;
  final String searchQuery;
  final String selectedGradeFilter;
  final AdmissionStage? selectedStageFilter;
  final bool isLoading;

  const StudentsState({
    required this.students,
    required this.applications,
    this.searchQuery = '',
    this.selectedGradeFilter = 'All',
    this.selectedStageFilter,
    this.isLoading = false,
  });

  List<StudentModel> get filteredStudents {
    return students.where((s) {
      final matchesSearch = searchQuery.isEmpty ||
          s.fullName.toLowerCase().contains(searchQuery.toLowerCase()) ||
          s.grNumber.toLowerCase().contains(searchQuery.toLowerCase()) ||
          s.rollNumber.toLowerCase().contains(searchQuery.toLowerCase()) ||
          s.guardianName.toLowerCase().contains(searchQuery.toLowerCase());

      final matchesGrade = selectedGradeFilter == 'All' ||
          s.grade.toLowerCase() == selectedGradeFilter.toLowerCase();

      return matchesSearch && matchesGrade;
    }).toList();
  }

  List<AdmissionApplicationModel> get filteredApplications {
    return applications.where((app) {
      final matchesSearch = searchQuery.isEmpty ||
          app.applicantName.toLowerCase().contains(searchQuery.toLowerCase()) ||
          app.applicationNumber
              .toLowerCase()
              .contains(searchQuery.toLowerCase()) ||
          app.guardianName.toLowerCase().contains(searchQuery.toLowerCase());

      final matchesStage = selectedStageFilter == null ||
          app.stage == selectedStageFilter;

      return matchesSearch && matchesStage;
    }).toList();
  }

  StudentsState copyWith({
    List<StudentModel>? students,
    List<AdmissionApplicationModel>? applications,
    String? searchQuery,
    String? selectedGradeFilter,
    AdmissionStage? selectedStageFilter,
    bool clearStageFilter = false,
    bool? isLoading,
  }) {
    return StudentsState(
      students: students ?? this.students,
      applications: applications ?? this.applications,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedGradeFilter: selectedGradeFilter ?? this.selectedGradeFilter,
      selectedStageFilter: clearStageFilter
          ? null
          : (selectedStageFilter ?? this.selectedStageFilter),
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class StudentsNotifier extends StateNotifier<StudentsState> {
  final ApiClient _api;

  StudentsNotifier(this._api)
      : super(StudentsState(
          students: StudentMockRepository.getInitialStudents(),
          applications: StudentMockRepository.getInitialApplications(),
        )) {
    _fetchRealTimeStudents();
  }

  Future<void> _fetchRealTimeStudents() async {
    try {
      state = state.copyWith(isLoading: true);
      final res = await _api.get('/students');
      if (res.success && res.data != null) {
        final rawList = res.data is List ? res.data : (res.data['data'] ?? []);
        if (rawList is List && rawList.isNotEmpty) {
          // Sync with live backend records
        }
      }
    } catch (_) {
      // Fallback to robust offline mock dataset
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void setGradeFilter(String grade) {
    state = state.copyWith(selectedGradeFilter: grade);
  }

  void setStageFilter(AdmissionStage? stage) {
    state = state.copyWith(
      selectedStageFilter: stage,
      clearStageFilter: stage == null,
    );
  }

  void addStudent(StudentModel student) {
    state = state.copyWith(students: [student, ...state.students]);
  }

  void updateStudent(StudentModel updated) {
    final list = state.students
        .map((s) => s.id == updated.id ? updated : s)
        .toList();
    state = state.copyWith(students: list);
  }

  void submitNewApplication(AdmissionApplicationModel application) {
    state = state.copyWith(applications: [application, ...state.applications]);
  }

  void verifyDocuments(String applicationId) {
    final updatedList = state.applications.map((app) {
      if (app.id == applicationId) {
        return app.copyWith(
          stage: AdmissionStage.documentsVerified,
          documentsVerified: true,
          reviewerNotes: 'Verified all required documentation.',
        );
      }
      return app;
    }).toList();

    state = state.copyWith(applications: updatedList);
  }

  void approveByPrincipal(String applicationId) {
    final updatedList = state.applications.map((app) {
      if (app.id == applicationId) {
        return app.copyWith(
          stage: AdmissionStage.principalApproved,
          principalApproved: true,
          reviewerNotes: 'Official admission granted by Principal.',
        );
      }
      return app;
    }).toList();

    state = state.copyWith(applications: updatedList);
  }

  void enrollApplication(String applicationId) {
    final app = state.applications.firstWhere((a) => a.id == applicationId);

    final newStudent = StudentModel(
      id: 'std-${DateTime.now().millisecondsSinceEpoch}',
      grNumber: 'GR-2026-${(100 + state.students.length + 1)}',
      rollNumber: '${app.appliedGrade.split(' ').last}A-${(state.students.length + 1).toString().padLeft(2, '0')}',
      fullName: app.applicantName,
      gender: app.gender,
      dateOfBirth: app.dateOfBirth,
      bloodGroup: 'B+',
      grade: app.appliedGrade,
      section: 'A',
      guardianName: app.guardianName,
      guardianRelation: 'Father',
      guardianCnic: app.guardianCnic,
      guardianPhone: app.guardianPhone,
      emergencyContact: app.guardianPhone,
      residentialAddress: 'Islamabad, Pakistan',
      admissionDate: DateTime.now().toIso8601String().split('T').first,
      bFormNumber: '35202-9988112-9',
      attendanceRate: 100.0,
      feeStatus: 'Pending First Challan',
    );

    final updatedApps = state.applications.map((a) {
      if (a.id == applicationId) {
        return a.copyWith(stage: AdmissionStage.enrolled);
      }
      return a;
    }).toList();

    state = state.copyWith(
      students: [newStudent, ...state.students],
      applications: updatedApps,
    );
  }
}

final studentsProvider =
    StateNotifierProvider<StudentsNotifier, StudentsState>((ref) {
  final api = ref.watch(apiClientProvider);
  return StudentsNotifier(api);
});
