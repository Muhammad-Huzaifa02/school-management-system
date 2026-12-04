import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../auth/domain/user_role.dart';

enum ApprovalDecisionStatus {
  pending('Pending Decision', AppColors.warning, Icons.hourglass_top_rounded),
  approved('Approved', AppColors.success, Icons.check_circle_rounded),
  rejected('Rejected', AppColors.error, Icons.cancel_rounded),
  escalated('Escalated', AppColors.info, Icons.trending_up_rounded);

  const ApprovalDecisionStatus(this.displayName, this.color, this.icon);

  final String displayName;
  final Color color;
  final IconData icon;
}

class ApprovalRequestModel {
  final String id;
  final String requestCode;
  final String module;
  final String requestType;
  final String title;
  final String description;
  final double? amountPkr;
  final String requestedByName;
  final UserRole assignedRole;
  final ApprovalDecisionStatus status;
  final String? decisionByName;
  final String? decisionComment;
  final DateTime createdAt;
  final DateTime? decidedAt;

  const ApprovalRequestModel({
    required this.id,
    required this.requestCode,
    required this.module,
    required this.requestType,
    required this.title,
    required this.description,
    this.amountPkr,
    required this.requestedByName,
    required this.assignedRole,
    required this.status,
    this.decisionByName,
    this.decisionComment,
    required this.createdAt,
    this.decidedAt,
  });

  ApprovalRequestModel copyWith({
    ApprovalDecisionStatus? status,
    String? decisionByName,
    String? decisionComment,
    DateTime? decidedAt,
  }) {
    return ApprovalRequestModel(
      id: id,
      requestCode: requestCode,
      module: module,
      requestType: requestType,
      title: title,
      description: description,
      amountPkr: amountPkr,
      requestedByName: requestedByName,
      assignedRole: assignedRole,
      status: status ?? this.status,
      decisionByName: decisionByName ?? this.decisionByName,
      decisionComment: decisionComment ?? this.decisionComment,
      createdAt: createdAt,
      decidedAt: decidedAt ?? this.decidedAt,
    );
  }
}
