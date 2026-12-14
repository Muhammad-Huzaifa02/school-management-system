import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/attendance_model.dart';
import '../domain/timetable_model.dart';
import '../domain/homework_model.dart';
import '../data/academics_mock_repository.dart';

class AcademicsState {
  final List<SectionAttendanceSession> attendanceSessions;
  final List<TimetablePeriod> timetablePeriods;
  final List<HomeworkModel> homeworks;
  final List<TeacherSubstitution> substitutions;
  final String selectedGrade;
  final String selectedSection;
  final String selectedDate;
  final bool isLoading;

  const AcademicsState({
    required this.attendanceSessions,
    required this.timetablePeriods,
    required this.homeworks,
    required this.substitutions,
    this.selectedGrade = 'Grade 10',
    this.selectedSection = 'A',
    this.selectedDate = '2026-11-23',
    this.isLoading = false,
  });

  SectionAttendanceSession? get activeSession {
    try {
      return attendanceSessions.firstWhere(
        (s) =>
            s.grade == selectedGrade &&
            s.section == selectedSection &&
            s.date == selectedDate,
      );
    } catch (_) {
      return attendanceSessions.isNotEmpty ? attendanceSessions.first : null;
    }
  }

  AcademicsState copyWith({
    List<SectionAttendanceSession>? attendanceSessions,
    List<TimetablePeriod>? timetablePeriods,
    List<HomeworkModel>? homeworks,
    List<TeacherSubstitution>? substitutions,
    String? selectedGrade,
    String? selectedSection,
    String? selectedDate,
    bool? isLoading,
  }) {
    return AcademicsState(
      attendanceSessions: attendanceSessions ?? this.attendanceSessions,
      timetablePeriods: timetablePeriods ?? this.timetablePeriods,
      homeworks: homeworks ?? this.homeworks,
      substitutions: substitutions ?? this.substitutions,
      selectedGrade: selectedGrade ?? this.selectedGrade,
      selectedSection: selectedSection ?? this.selectedSection,
      selectedDate: selectedDate ?? this.selectedDate,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class AcademicsNotifier extends StateNotifier<AcademicsState> {
  AcademicsNotifier()
      : super(AcademicsState(
          attendanceSessions:
              AcademicsMockRepository.getInitialAttendanceSessions(),
          timetablePeriods: AcademicsMockRepository.getTimetableForGrade10A(),
          homeworks: AcademicsMockRepository.getInitialHomeworks(),
          substitutions: AcademicsMockRepository.getInitialSubstitutions(),
        ));

  void selectClass(String grade, String section) {
    state = state.copyWith(selectedGrade: grade, selectedSection: section);
  }

  void updateStudentAttendance(
    String sessionId,
    String studentId,
    AttendanceStatus status, {
    String? remarks,
  }) {
    final updatedSessions = state.attendanceSessions.map((session) {
      if (session.id == sessionId) {
        final updatedRecords = session.records.map((r) {
          if (r.studentId == studentId) {
            return r.copyWith(status: status, remarks: remarks);
          }
          return r;
        }).toList();

        return SectionAttendanceSession(
          id: session.id,
          grade: session.grade,
          section: session.section,
          date: session.date,
          markedByTeacher: session.markedByTeacher,
          records: updatedRecords,
          isSubmitted: session.isSubmitted,
        );
      }
      return session;
    }).toList();

    state = state.copyWith(attendanceSessions: updatedSessions);
  }

  void markAllPresent(String sessionId) {
    final updatedSessions = state.attendanceSessions.map((session) {
      if (session.id == sessionId) {
        final updatedRecords = session.records.map((r) {
          return r.copyWith(status: AttendanceStatus.present);
        }).toList();

        return SectionAttendanceSession(
          id: session.id,
          grade: session.grade,
          section: session.section,
          date: session.date,
          markedByTeacher: session.markedByTeacher,
          records: updatedRecords,
          isSubmitted: session.isSubmitted,
        );
      }
      return session;
    }).toList();

    state = state.copyWith(attendanceSessions: updatedSessions);
  }

  void addHomework(HomeworkModel homework) {
    state = state.copyWith(homeworks: [homework, ...state.homeworks]);
  }

  void addTeacherSubstitution(TeacherSubstitution sub) {
    state = state.copyWith(substitutions: [sub, ...state.substitutions]);
  }

  void addTimetablePeriod(TimetablePeriod period) {
    state = state.copyWith(timetablePeriods: [...state.timetablePeriods, period]);
  }

  void initializeAttendanceSession(
    String grade,
    String section,
    String teacherName,
    List<dynamic> registeredStudents,
  ) {
    final dateStr = DateTime.now().toIso8601String().split('T').first;
    
    final records = registeredStudents.map((s) {
      return StudentAttendanceRecord(
        studentId: s.id,
        rollNumber: s.rollNumber ?? '10A-01',
        studentName: s.fullName ?? 'Student',
        status: AttendanceStatus.present,
      );
    }).toList();

    final newSession = SectionAttendanceSession(
      id: 'att-${grade.replaceAll(' ', '').toLowerCase()}-$section-${DateTime.now().millisecondsSinceEpoch}',
      grade: grade,
      section: section,
      date: dateStr,
      markedByTeacher: teacherName,
      records: records.isEmpty
          ? [
              const StudentAttendanceRecord(
                studentId: 'std-001',
                rollNumber: '10A-01',
                studentName: 'Muhammad Ali Khan',
                status: AttendanceStatus.present,
              ),
              const StudentAttendanceRecord(
                studentId: 'std-002',
                rollNumber: '10A-02',
                studentName: 'Hamza Bilal',
                status: AttendanceStatus.present,
              ),
            ]
          : records,
      isSubmitted: true,
    );

    state = state.copyWith(
      selectedGrade: grade,
      selectedSection: section,
      selectedDate: dateStr,
      attendanceSessions: [newSession, ...state.attendanceSessions],
    );
  }
}

final academicsProvider =
    StateNotifierProvider<AcademicsNotifier, AcademicsState>((ref) {
  return AcademicsNotifier();
});
