import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

enum ChallanStatus {
  unpaid,
  paid,
  partiallyPaid,
  overdue,
}

extension ChallanStatusExtension on ChallanStatus {
  String get displayName {
    switch (this) {
      case ChallanStatus.unpaid:
        return 'Unpaid';
      case ChallanStatus.paid:
        return 'Paid';
      case ChallanStatus.partiallyPaid:
        return 'Partially Paid';
      case ChallanStatus.overdue:
        return 'Overdue';
    }
  }

  Color get color {
    switch (this) {
      case ChallanStatus.unpaid:
        return AppColors.warning;
      case ChallanStatus.paid:
        return AppColors.success;
      case ChallanStatus.partiallyPaid:
        return AppColors.info;
      case ChallanStatus.overdue:
        return AppColors.error;
    }
  }
}

class FeeItem {
  final String head;
  final double amount;

  const FeeItem(this.head, this.amount);
}

class FeeChallanModel {
  final String id;
  final String challanNumber;
  final String studentId;
  final String studentName;
  final String rollNumber;
  final String grNumber;
  final String grade;
  final String section;
  final String monthYear; // e.g. "November 2026"
  final String issueDate;
  final String dueDate;
  final List<FeeItem> items;
  final double lateFee;
  final ChallanStatus status;
  final String? paymentDate;
  final String? receiptNumber;
  final String? paymentMethod;

  const FeeChallanModel({
    required this.id,
    required this.challanNumber,
    required this.studentId,
    required this.studentName,
    required this.rollNumber,
    required this.grNumber,
    required this.grade,
    required this.section,
    required this.monthYear,
    required this.issueDate,
    required this.dueDate,
    required this.items,
    this.lateFee = 500.0,
    this.status = ChallanStatus.unpaid,
    this.paymentDate,
    this.receiptNumber,
    this.paymentMethod,
  });

  double get subTotal => items.fold(0.0, (acc, item) => acc + item.amount);
  double get totalPayable => subTotal;
  double get totalPayableAfterDueDate => subTotal + lateFee;

  FeeChallanModel copyWith({
    String? id,
    String? challanNumber,
    String? studentId,
    String? studentName,
    String? rollNumber,
    String? grNumber,
    String? grade,
    String? section,
    String? monthYear,
    String? issueDate,
    String? dueDate,
    List<FeeItem>? items,
    double? lateFee,
    ChallanStatus? status,
    String? paymentDate,
    String? receiptNumber,
    String? paymentMethod,
  }) {
    return FeeChallanModel(
      id: id ?? this.id,
      challanNumber: challanNumber ?? this.challanNumber,
      studentId: studentId ?? this.studentId,
      studentName: studentName ?? this.studentName,
      rollNumber: rollNumber ?? this.rollNumber,
      grNumber: grNumber ?? this.grNumber,
      grade: grade ?? this.grade,
      section: section ?? this.section,
      monthYear: monthYear ?? this.monthYear,
      issueDate: issueDate ?? this.issueDate,
      dueDate: dueDate ?? this.dueDate,
      items: items ?? this.items,
      lateFee: lateFee ?? this.lateFee,
      status: status ?? this.status,
      paymentDate: paymentDate ?? this.paymentDate,
      receiptNumber: receiptNumber ?? this.receiptNumber,
      paymentMethod: paymentMethod ?? this.paymentMethod,
    );
  }
}
