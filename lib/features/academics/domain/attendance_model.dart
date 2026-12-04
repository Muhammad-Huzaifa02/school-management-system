import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

enum AttendanceStatus {
  present,
  absent,
  late,
  leave,
}

extension AttendanceStatusExtension on AttendanceStatus {
  String get displayName {
    switch (this) {
      case AttendanceStatus.present:
        return 'Present';
      case AttendanceStatus.absent:
        return 'Absent';
      case AttendanceStatus.late:
        return 'Late';
      case AttendanceStatus.leave:
        return 'Approved Leave';
    }
  }

  Color get color {
    switch (this) {
      case AttendanceStatus.present:
        return AppColors.success;
      case AttendanceStatus.absent:
        return AppColors.error;
      case AttendanceStatus.late:
        return AppColors.warning;
      case AttendanceStatus.leave:
        return AppColors.info;
    }
  }

  String get shortCode {
    switch (this) {
      case AttendanceStatus.present:
        return 'P';
      case AttendanceStatus.absent:
        return 'A';
      case AttendanceStatus.late:
        return 'L';
      case AttendanceStatus.leave:
        return 'LV';
    }
  }
}

class StudentAttendanceRecord {
  final String studentId;
  final String rollNumber;
  final String studentName;
  final AttendanceStatus status;
  final String? remarks;

  const StudentAttendanceRecord({
    required this.studentId,
    required this.rollNumber,
    required this.studentName,
    this.status = AttendanceStatus.present,
    this.remarks,
  });

  StudentAttendanceRecord copyWith({
    String? studentId,
    String? rollNumber,
    String? studentName,
    AttendanceStatus? status,
    String? remarks,
  }) {
    return StudentAttendanceRecord(
      studentId: studentId ?? this.studentId,
      rollNumber: rollNumber ?? this.rollNumber,
      studentName: studentName ?? this.studentName,
      status: status ?? this.status,
      remarks: remarks ?? this.remarks,
    );
  }
}

class SectionAttendanceSession {
  final String id;
  final String grade;
  final String section;
  final String date;
  final String markedByTeacher;
  final List<StudentAttendanceRecord> records;
  final bool isSubmitted;

  const SectionAttendanceSession({
    required this.id,
    required this.grade,
    required this.section,
    required this.date,
    required this.markedByTeacher,
    required this.records,
    this.isSubmitted = true,
  });

  int get presentCount =>
      records.where((r) => r.status == AttendanceStatus.present).length;
  int get absentCount =>
      records.where((r) => r.status == AttendanceStatus.absent).length;
  int get lateCount =>
      records.where((r) => r.status == AttendanceStatus.late).length;
  int get leaveCount =>
      records.where((r) => r.status == AttendanceStatus.leave).length;
  double get attendancePercentage => records.isEmpty
      ? 0.0
      : (presentCount + lateCount) / records.length * 100;
}
