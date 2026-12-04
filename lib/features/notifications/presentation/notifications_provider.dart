import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../../auth/presentation/auth_provider.dart';
import '../domain/notification_model.dart';

class NotificationsNotifier extends StateNotifier<List<AppNotificationModel>> {
  final ApiClient _api;

  NotificationsNotifier(this._api) : super(_initialNotifications) {
    refreshFromBackend();
  }

  static final List<AppNotificationModel> _initialNotifications = [
    AppNotificationModel(
      id: 'notif-1',
      title: 'Owner Approval Required: APR-2026-0001',
      message:
          'PKR 145,000 Physics Lab Solar UPS procurement exceeds PKR 50,000 policy limit.',
      channel: 'IN_APP',
      priority: AppNotificationPriority.high,
      actionRoute: '/approvals',
      createdAt: DateTime.now().subtract(const Duration(minutes: 18)),
    ),
    AppNotificationModel(
      id: 'notif-2',
      title: 'Admission Dossier Verified',
      message:
          'Hamza Tariq (Grade 9) B-Form & Leaving Certificate ready for Principal sign-off.',
      channel: 'IN_APP',
      priority: AppNotificationPriority.normal,
      actionRoute: '/approvals',
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
    ),
    AppNotificationModel(
      id: 'notif-3',
      title: 'Fee Recovery Alert — March 2026',
      message:
          '71.8% monthly fee collection achieved. 142 guardians scheduled for automated WhatsApp reminder.',
      channel: 'WHATSAPP',
      priority: AppNotificationPriority.normal,
      actionRoute: '/finance',
      createdAt: DateTime.now().subtract(const Duration(hours: 4)),
    ),
    AppNotificationModel(
      id: 'notif-4',
      title: 'Mid-Term Examination Date Sheet Published',
      message:
          'Grade 9 & 10 examinations commence March 15, 2026 in Examination Hall A.',
      channel: 'EMAIL',
      priority: AppNotificationPriority.low,
      isRead: true,
      actionRoute: '/examinations',
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
  ];

  Future<void> refreshFromBackend() async {
    final res = await _api.get('/notifications');
    if (res.success && res.data is List) {
      final list = (res.data as List).map((item) {
        return AppNotificationModel(
          id: item['id'] ?? '',
          title: item['title'] ?? '',
          message: item['message'] ?? '',
          channel: item['channel'] ?? 'IN_APP',
          priority: _parsePriority(item['priority']),
          isRead: item['isRead'] ?? false,
          actionRoute: item['actionRoute'],
          createdAt:
              DateTime.tryParse(item['createdAt'] ?? '') ?? DateTime.now(),
        );
      }).toList();
      if (list.isNotEmpty) {
        state = list;
      }
    }
  }

  AppNotificationPriority _parsePriority(String? raw) {
    switch (raw) {
      case 'URGENT':
        return AppNotificationPriority.urgent;
      case 'HIGH':
        return AppNotificationPriority.high;
      case 'LOW':
        return AppNotificationPriority.low;
      default:
        return AppNotificationPriority.normal;
    }
  }

  Future<void> markRead(String id) async {
    state = [
      for (final n in state)
        if (n.id == id) n.copyWith(isRead: true) else n,
    ];
    await _api.patch('/notifications/$id/read', {});
  }

  Future<void> markAllRead() async {
    state = [for (final n in state) n.copyWith(isRead: true)];
    await _api.patch('/notifications/read-all', {});
  }

  Future<void> sendBroadcast({
    required String title,
    required String message,
    String channel = 'IN_APP',
  }) async {
    await _api.post('/notifications/broadcast', {
      'title': title,
      'message': message,
      'channel': channel,
    });
    state = [
      AppNotificationModel(
        id: 'notif-${DateTime.now().millisecondsSinceEpoch}',
        title: title,
        message: message,
        channel: channel,
        priority: AppNotificationPriority.high,
        createdAt: DateTime.now(),
      ),
      ...state,
    ];
  }
}

final notificationsProvider =
    StateNotifierProvider<NotificationsNotifier, List<AppNotificationModel>>(
        (ref) {
  final api = ref.watch(apiClientProvider);
  ref.watch(authProvider);
  return NotificationsNotifier(api);
});
