class TimetablePeriod {
  final int periodNumber;
  final String timeSlot;
  final String subject;
  final String teacherName;
  final String roomNumber;
  final String grade;
  final String section;
  final bool hasSubstitution;
  final String? substituteTeacherName;

  const TimetablePeriod({
    required this.periodNumber,
    required this.timeSlot,
    required this.subject,
    required this.teacherName,
    required this.roomNumber,
    required this.grade,
    required this.section,
    this.hasSubstitution = false,
    this.substituteTeacherName,
  });

  TimetablePeriod copyWith({
    int? periodNumber,
    String? timeSlot,
    String? subject,
    String? teacherName,
    String? roomNumber,
    String? grade,
    String? section,
    bool? hasSubstitution,
    String? substituteTeacherName,
  }) {
    return TimetablePeriod(
      periodNumber: periodNumber ?? this.periodNumber,
      timeSlot: timeSlot ?? this.timeSlot,
      subject: subject ?? this.subject,
      teacherName: teacherName ?? this.teacherName,
      roomNumber: roomNumber ?? this.roomNumber,
      grade: grade ?? this.grade,
      section: section ?? this.section,
      hasSubstitution: hasSubstitution ?? this.hasSubstitution,
      substituteTeacherName:
          substituteTeacherName ?? this.substituteTeacherName,
    );
  }
}

class TeacherSubstitution {
  final String id;
  final String originalTeacher;
  final String substituteTeacher;
  final String date;
  final String period;
  final String grade;
  final String section;
  final String subject;
  final String reason;
  final bool isApprovedByVP;

  const TeacherSubstitution({
    required this.id,
    required this.originalTeacher,
    required this.substituteTeacher,
    required this.date,
    required this.period,
    required this.grade,
    required this.section,
    required this.subject,
    required this.reason,
    this.isApprovedByVP = true,
  });
}
