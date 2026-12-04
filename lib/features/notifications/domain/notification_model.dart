import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

enum AppNotificationPriority {
  low('Low', AppColors.info),
  normal('Normal', AppColors.primary),
  high('High', AppColors.warning),
  urgent('Urgent', AppColors.error);

  const AppNotificationPriority(this.label, this.color);

  final String label;
  final Color color;
}

class AppNotificationModel {
  final String id;
  final String title;
  final String message;
  final String channel;
  final AppNotificationPriority priority;
  final bool isRead;
  final String? actionRoute;
  final DateTime createdAt;

  const AppNotificationModel({
    required this.id,
    required this.title,
    required this.message,
    this.channel = 'IN_APP',
    this.priority = AppNotificationPriority.normal,
    this.isRead = false,
    this.actionRoute,
    required this.createdAt,
  });

  AppNotificationModel copyWith({bool? isRead}) {
    return AppNotificationModel(
      id: id,
      title: title,
      message: message,
      channel: channel,
      priority: priority,
      isRead: isRead ?? this.isRead,
      actionRoute: actionRoute,
      createdAt: createdAt,
    );
  }
}
