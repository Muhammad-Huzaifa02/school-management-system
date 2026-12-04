import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/exam_schedule_model.dart';
import '../domain/report_card_model.dart';
import '../data/examinations_mock_repository.dart';

class ExaminationsState {
  final List<ExamScheduleItem> schedules;
  final List<StudentReportCard> reportCards;
  final String selectedTerm;
  final String selectedGrade;
  final bool isLoading;

  const ExaminationsState({
    required this.schedules,
    required this.reportCards,
    this.selectedTerm = 'Mid-Term Examinations 2026',
    this.selectedGrade = 'Grade 10',
    this.isLoading = false,
  });

  List<ExamScheduleItem> get filteredSchedules => schedules
      .where((s) => s.term == selectedTerm && s.grade == selectedGrade)
      .toList();

  List<StudentReportCard> get filteredReportCards => reportCards
      .where((r) => r.term == selectedTerm && r.grade == selectedGrade)
      .toList();

  ExaminationsState copyWith({
    List<ExamScheduleItem>? schedules,
    List<StudentReportCard>? reportCards,
    String? selectedTerm,
    String? selectedGrade,
    bool? isLoading,
  }) {
    return ExaminationsState(
      schedules: schedules ?? this.schedules,
      reportCards: reportCards ?? this.reportCards,
      selectedTerm: selectedTerm ?? this.selectedTerm,
      selectedGrade: selectedGrade ?? this.selectedGrade,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class ExaminationsNotifier extends StateNotifier<ExaminationsState> {
  ExaminationsNotifier()
      : super(ExaminationsState(
          schedules: ExaminationsMockRepository.getInitialExamSchedules(),
          reportCards: ExaminationsMockRepository.getInitialReportCards(),
        ));

  void setGrade(String grade) {
    state = state.copyWith(selectedGrade: grade);
  }

  void setTerm(String term) {
    state = state.copyWith(selectedTerm: term);
  }

  void addExamSchedule(ExamScheduleItem item) {
    state = state.copyWith(schedules: [...state.schedules, item]);
  }

  void updateMarks(String reportCardId, String subjectName, double marks) {
    final updatedCards = state.reportCards.map((rc) {
      if (rc.id == reportCardId) {
        final updatedSubjects = rc.subjectMarks.map((sm) {
          if (sm.subjectName == subjectName) {
            return SubjectMark(
              subjectName: sm.subjectName,
              obtainedMarks: marks,
              totalMarks: sm.totalMarks,
              remarks: marks >= 70 ? 'Distinction' : (marks >= 50 ? 'Good' : 'Needs Focus'),
            );
          }
          return sm;
        }).toList();

        return rc.copyWith(subjectMarks: updatedSubjects);
      }
      return rc;
    }).toList();

    state = state.copyWith(reportCards: updatedCards);
  }

  void approveReportCardByPrincipal(String reportCardId) {
    final updated = state.reportCards.map((rc) {
      if (rc.id == reportCardId) {
        return rc.copyWith(isApprovedByPrincipal: true);
      }
      return rc;
    }).toList();

    state = state.copyWith(reportCards: updated);
  }
}

final examinationsProvider =
    StateNotifierProvider<ExaminationsNotifier, ExaminationsState>((ref) {
  return ExaminationsNotifier();
});
