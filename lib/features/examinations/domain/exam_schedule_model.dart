class ExamScheduleItem {
  final String id;
  final String term; // e.g. "Mid-Term Examinations 2026"
  final String subject;
  final String grade;
  final String date;
  final String time;
  final int totalMarks;
  final int passingMarks;
  final String roomHall;

  const ExamScheduleItem({
    required this.id,
    required this.term,
    required this.subject,
    required this.grade,
    required this.date,
    required this.time,
    required this.totalMarks,
    required this.passingMarks,
    required this.roomHall,
  });
}
