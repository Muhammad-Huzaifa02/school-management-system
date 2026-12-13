import '../domain/attendance_model.dart';
import '../domain/timetable_model.dart';
import '../domain/homework_model.dart';

class AcademicsMockRepository {
  static List<SectionAttendanceSession> getInitialAttendanceSessions() {
    return [];
  }

  static List<TimetablePeriod> getTimetableForGrade10A() {
    return [];
  }

  static List<HomeworkModel> getInitialHomeworks() {
    return [];
  }

  static List<TeacherSubstitution> getInitialSubstitutions() {
    return [];
  }
}
