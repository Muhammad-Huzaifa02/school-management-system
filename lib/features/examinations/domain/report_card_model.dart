import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class SubjectMark {
  final String subjectName;
  final double obtainedMarks;
  final double totalMarks;
  final String? remarks;

  const SubjectMark({
    required this.subjectName,
    required this.obtainedMarks,
    required this.totalMarks,
    this.remarks,
  });

  double get percentage =>
      totalMarks > 0 ? (obtainedMarks / totalMarks) * 100 : 0.0;

  String get letterGrade {
    if (percentage >= 90) return 'A+';
    if (percentage >= 80) return 'A';
    if (percentage >= 70) return 'B';
    if (percentage >= 60) return 'C';
    if (percentage >= 50) return 'D';
    return 'F';
  }

  Color get gradeColor {
    if (percentage >= 80) return AppColors.success;
    if (percentage >= 60) return AppColors.info;
    if (percentage >= 50) return AppColors.warning;
    return AppColors.error;
  }
}

class StudentReportCard {
  final String id;
  final String studentId;
  final String studentName;
  final String rollNumber;
  final String grNumber;
  final String grade;
  final String section;
  final String term;
  final List<SubjectMark> subjectMarks;
  final String classPosition;
  final double attendancePercentage;
  final String generalRemarks;
  final bool isApprovedByPrincipal;
  final bool isPublished;

  const StudentReportCard({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.rollNumber,
    required this.grNumber,
    required this.grade,
    required this.section,
    required this.term,
    required this.subjectMarks,
    required this.classPosition,
    required this.attendancePercentage,
    required this.generalRemarks,
    this.isApprovedByPrincipal = true,
    this.isPublished = true,
  });

  double get totalObtained =>
      subjectMarks.fold(0.0, (acc, s) => acc + s.obtainedMarks);
  double get grandTotal =>
      subjectMarks.fold(0.0, (acc, s) => acc + s.totalMarks);
  double get overallPercentage =>
      grandTotal > 0 ? (totalObtained / grandTotal) * 100 : 0.0;

  String get overallGrade {
    if (overallPercentage >= 90) return 'A+';
    if (overallPercentage >= 80) return 'A';
    if (overallPercentage >= 70) return 'B';
    if (overallPercentage >= 60) return 'C';
    if (overallPercentage >= 50) return 'D';
    return 'F';
  }

  Color get overallGradeColor {
    if (overallPercentage >= 80) return AppColors.success;
    if (overallPercentage >= 60) return AppColors.info;
    if (overallPercentage >= 50) return AppColors.warning;
    return AppColors.error;
  }

  StudentReportCard copyWith({
    String? id,
    String? studentId,
    String? studentName,
    String? rollNumber,
    String? grNumber,
    String? grade,
    String? section,
    String? term,
    List<SubjectMark>? subjectMarks,
    String? classPosition,
    double? attendancePercentage,
    String? generalRemarks,
    bool? isApprovedByPrincipal,
    bool? isPublished,
  }) {
    return StudentReportCard(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      studentName: studentName ?? this.studentName,
      rollNumber: rollNumber ?? this.rollNumber,
      grNumber: grNumber ?? this.grNumber,
      grade: grade ?? this.grade,
      section: section ?? this.section,
      term: term ?? this.term,
      subjectMarks: subjectMarks ?? this.subjectMarks,
      classPosition: classPosition ?? this.classPosition,
      attendancePercentage: attendancePercentage ?? this.attendancePercentage,
      generalRemarks: generalRemarks ?? this.generalRemarks,
      isApprovedByPrincipal:
          isApprovedByPrincipal ?? this.isApprovedByPrincipal,
      isPublished: isPublished ?? this.isPublished,
    );
  }
}
