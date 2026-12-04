class HomeworkModel {
  final String id;
  final String title;
  final String description;
  final String subject;
  final String grade;
  final String section;
  final String assignedDate;
  final String dueDate;
  final String assignedByTeacher;
  final int totalStudents;
  final int submittedCount;
  final int reviewedCount;
  final String? attachmentName;

  const HomeworkModel({
    required this.id,
    required this.title,
    required this.description,
    required this.subject,
    required this.grade,
    required this.section,
    required this.assignedDate,
    required this.dueDate,
    required this.assignedByTeacher,
    required this.totalStudents,
    required this.submittedCount,
    required this.reviewedCount,
    this.attachmentName,
  });

  HomeworkModel copyWith({
    String? id,
    String? title,
    String? description,
    String? subject,
    String? grade,
    String? section,
    String? assignedDate,
    String? dueDate,
    String? assignedByTeacher,
    int? totalStudents,
    int? submittedCount,
    int? reviewedCount,
    String? attachmentName,
  }) {
    return HomeworkModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      subject: subject ?? this.subject,
      grade: grade ?? this.grade,
      section: section ?? this.section,
      assignedDate: assignedDate ?? this.assignedDate,
      dueDate: dueDate ?? this.dueDate,
      assignedByTeacher: assignedByTeacher ?? this.assignedByTeacher,
      totalStudents: totalStudents ?? this.totalStudents,
      submittedCount: submittedCount ?? this.submittedCount,
      reviewedCount: reviewedCount ?? this.reviewedCount,
      attachmentName: attachmentName ?? this.attachmentName,
    );
  }
}
