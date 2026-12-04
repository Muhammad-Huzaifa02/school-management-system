import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

enum StaffStatus {
  active,
  onLeave,
  resigned,
}

extension StaffStatusExtension on StaffStatus {
  String get displayName {
    switch (this) {
      case StaffStatus.active:
        return 'Active Faculty';
      case StaffStatus.onLeave:
        return 'On Approved Leave';
      case StaffStatus.resigned:
        return 'Resigned';
    }
  }

  Color get color {
    switch (this) {
      case StaffStatus.active:
        return AppColors.success;
      case StaffStatus.onLeave:
        return AppColors.warning;
      case StaffStatus.resigned:
        return AppColors.error;
    }
  }
}

class StaffModel {
  final String id;
  final String staffId;
  final String fullName;
  final String designation;
  final String department;
  final String qualification;
  final String joiningDate;
  final String phone;
  final String email;
  final String cnic;
  final double basicSalary;
  final double allowances;
  final double deductions;
  final StaffStatus status;
  final List<String> assignedSubjects;

  const StaffModel({
    required this.id,
    required this.staffId,
    required this.fullName,
    required this.designation,
    required this.department,
    required this.qualification,
    required this.joiningDate,
    required this.phone,
    required this.email,
    required this.cnic,
    required this.basicSalary,
    this.allowances = 5000.0,
    this.deductions = 0.0,
    this.status = StaffStatus.active,
    required this.assignedSubjects,
  });

  double get netSalary => basicSalary + allowances - deductions;

  StaffModel copyWith({
    String? id,
    String? staffId,
    String? fullName,
    String? designation,
    String? department,
    String? qualification,
    String? joiningDate,
    String? phone,
    String? email,
    String? cnic,
    double? basicSalary,
    double? allowances,
    double? deductions,
    StaffStatus? status,
    List<String>? assignedSubjects,
  }) {
    return StaffModel(
      id: id ?? this.id,
      staffId: staffId ?? this.staffId,
      fullName: fullName ?? this.fullName,
      designation: designation ?? this.designation,
      department: department ?? this.department,
      qualification: qualification ?? this.qualification,
      joiningDate: joiningDate ?? this.joiningDate,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      cnic: cnic ?? this.cnic,
      basicSalary: basicSalary ?? this.basicSalary,
      allowances: allowances ?? this.allowances,
      deductions: deductions ?? this.deductions,
      status: status ?? this.status,
      assignedSubjects: assignedSubjects ?? this.assignedSubjects,
    );
  }
}
