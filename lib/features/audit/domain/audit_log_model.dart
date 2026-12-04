import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

enum AuditSeverity {
  info,
  warning,
  critical,
}

extension AuditSeverityExtension on AuditSeverity {
  Color get color {
    switch (this) {
      case AuditSeverity.info:
        return AppColors.info;
      case AuditSeverity.warning:
        return AppColors.warning;
      case AuditSeverity.critical:
        return AppColors.error;
    }
  }
}

class AuditLogEntry {
  final String id;
  final String eventType; // Financial, Auth, Academic, Admission, System
  final String actorName;
  final String actorRole;
  final String actionDetails;
  final String timestamp;
  final String ipAddress;
  final AuditSeverity severity;

  const AuditLogEntry({
    required this.id,
    required this.eventType,
    required this.actorName,
    required this.actorRole,
    required this.actionDetails,
    required this.timestamp,
    required this.ipAddress,
    this.severity = AuditSeverity.info,
  });
}
