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
}

final academicsProvider =
    StateNotifierProvider<AcademicsNotifier, AcademicsState>((ref) {
  return AcademicsNotifier();
});
