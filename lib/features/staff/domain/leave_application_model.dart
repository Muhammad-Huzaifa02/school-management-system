import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

enum LeaveStatus {
  pending,
  approved,
  rejected,
}

extension LeaveStatusExtension on LeaveStatus {
  String get displayName {
    switch (this) {
      case LeaveStatus.pending:
        return 'Pending Approval';
      case LeaveStatus.approved:
        return 'Approved';
      case LeaveStatus.rejected:
        return 'Rejected';
    }
  }

  Color get color {
    switch (this) {
      case LeaveStatus.pending:
        return AppColors.warning;
      case LeaveStatus.approved:
        return AppColors.success;
      case LeaveStatus.rejected:
        return AppColors.error;
    }
  }
}

class LeaveApplicationModel {
  final String id;
  final String staffId;
  final String staffName;
  final String leaveType; // Medical, Casual, Official
  final String startDate;
  final String endDate;
  final String reason;
  final LeaveStatus status;
  final bool isApprovedByVP;
  final bool isApprovedByPrincipal;

  const LeaveApplicationModel({
    required this.id,
    required this.staffId,
    required this.staffName,
    required this.leaveType,
    required this.startDate,
    required this.endDate,
    required this.reason,
    this.status = LeaveStatus.pending,
    this.isApprovedByVP = false,
    this.isApprovedByPrincipal = false,
  });

  LeaveApplicationModel copyWith({
    String? id,
    String? staffId,
    String? staffName,
    String? leaveType,
    String? startDate,
    String? endDate,
    String? reason,
    LeaveStatus? status,
    bool? isApprovedByVP,
    bool? isApprovedByPrincipal,
  }) {
    return LeaveApplicationModel(
      id: id ?? this.id,
      staffId: staffId ?? this.staffId,
      staffName: staffName ?? this.staffName,
      leaveType: leaveType ?? this.leaveType,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      reason: reason ?? this.reason,
      status: status ?? this.status,
      isApprovedByVP: isApprovedByVP ?? this.isApprovedByVP,
      isApprovedByPrincipal:
          isApprovedByPrincipal ?? this.isApprovedByPrincipal,
    );
  }
}
