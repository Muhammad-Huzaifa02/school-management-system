import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../../auth/domain/user_model.dart';
import '../../auth/domain/user_role.dart';
import '../../auth/presentation/auth_provider.dart';
import '../domain/approval_request_model.dart';

class ApprovalsNotifier extends StateNotifier<List<ApprovalRequestModel>> {
  final ApiClient _api;

  ApprovalsNotifier(this._api) : super(_initialMockApprovals) {
    refreshFromBackend();
  }

  static final List<ApprovalRequestModel> _initialMockApprovals = [
    ApprovalRequestModel(
      id: 'apr-1',
      requestCode: 'APR-2026-0001',
      module: 'FINANCE',
      requestType: 'EXPENSE_APPROVAL',
      title: 'Physics & Chemistry Lab Solar UPS Upgrade',
      description:
          'Procurement of 5kVA hybrid inverter and lithium battery bank for Senior Science Lab. Exceeds PKR 50,000 policy limit.',
      amountPkr: 145000,
      requestedByName: 'Sheikh Rizwan Ullah',
      assignedRole: UserRole.owner,
      status: ApprovalDecisionStatus.pending,
      createdAt: DateTime.now().subtract(const Duration(hours: 3)),
    ),
    ApprovalRequestModel(
      id: 'apr-2',
      requestCode: 'APR-2026-0002',
      module: 'ADMISSIONS',
      requestType: 'ADMISSION_FINALIZATION',
      title: 'New Admission Finalization — Hamza Tariq (Grade 9)',
      description:
          'B-Form, Birth Certificate, and previous school leaving certificate verified by Admissions Office.',
      requestedByName: 'Ms. Sadia Farooq',
      assignedRole: UserRole.principal,
      status: ApprovalDecisionStatus.pending,
      createdAt: DateTime.now().subtract(const Duration(hours: 5)),
    ),
    ApprovalRequestModel(
      id: 'apr-3',
      requestCode: 'APR-2026-0003',
      module: 'STAFF',
      requestType: 'LEAVE_APPROVAL',
      title: 'Medical Leave Request (3 Days) — Sir Kamran Rafiq',
      description:
          'Requesting 3 days medical leave. Period 2 & Period 4 Physics substitutions arranged by Vice Principal.',
      requestedByName: 'Sir Kamran Rafiq',
      assignedRole: UserRole.principal,
      status: ApprovalDecisionStatus.pending,
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
    ApprovalRequestModel(
      id: 'apr-4',
      requestCode: 'APR-2026-0004',
      module: 'EXAMINATIONS',
      requestType: 'RESULT_PUBLICATION',
      title: 'Mid-Term Examination Gazette — Class 10th (Matric)',
      description:
          'All subject marks verified and tabulated by Examination Controller. Ready for official publication lock.',
      requestedByName: 'Chaudhry Tariq Mahmood',
      assignedRole: UserRole.principal,
      status: ApprovalDecisionStatus.approved,
      decisionByName: 'Prof. Dr. Abdul Hameed',
      decisionComment: 'Gazette verified and cleared for student distribution.',
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
      decidedAt: DateTime.now().subtract(const Duration(days: 2)),
    ),
  ];

  Future<void> refreshFromBackend() async {
    final res = await _api.get('/approvals');
    if (res.success && res.data is List) {
      final list = (res.data as List).map((item) {
        return ApprovalRequestModel(
          id: item['id'] ?? '',
          requestCode: item['requestCode'] ?? '',
          module: item['module'] ?? 'GENERAL',
          requestType: item['requestType'] ?? '',
          title: item['title'] ?? '',
          description: item['description'] ?? '',
          amountPkr: (item['amountPkr'] as num?)?.toDouble(),
          requestedByName: item['requestedByName'] ?? 'System',
          assignedRole: UserModel.parseBackendRole(item['assignedRole']),
          status: _parseStatus(item['status']),
          decisionByName: item['decisionByName'],
          decisionComment: item['decisionComment'],
          createdAt: DateTime.tryParse(item['createdAt'] ?? '') ?? DateTime.now(),
          decidedAt: item['decidedAt'] != null
              ? DateTime.tryParse(item['decidedAt'])
              : null,
        );
      }).toList();
      if (list.isNotEmpty) {
        state = list;
      }
    }
  }

  ApprovalDecisionStatus _parseStatus(String? s) {
    switch (s) {
      case 'APPROVED':
        return ApprovalDecisionStatus.approved;
      case 'REJECTED':
        return ApprovalDecisionStatus.rejected;
      case 'ESCALATED':
        return ApprovalDecisionStatus.escalated;
      default:
        return ApprovalDecisionStatus.pending;
    }
  }

  Future<String?> decide({
    required String id,
    required bool approve,
    required String comment,
    required UserModel actor,
  }) async {
    final index = state.indexWhere((e) => e.id == id);
    if (index == -1) return 'Approval request not found.';
    final item = state[index];

    if (actor.role != UserRole.owner && actor.role != item.assignedRole) {
      return 'Authority Denied: Only ${item.assignedRole.displayName} or Owner can authorize ${item.requestCode}.';
    }

    final decisionStr = approve ? 'APPROVED' : 'REJECTED';
    await _api.patch('/approvals/$id/decide', {
      'decision': decisionStr,
      'comment': comment,
    });

    final updated = item.copyWith(
      status: approve
          ? ApprovalDecisionStatus.approved
          : ApprovalDecisionStatus.rejected,
      decisionByName: actor.name,
      decisionComment: comment.isEmpty
          ? (approve ? 'Approved under institutional policy' : 'Rejected')
          : comment,
      decidedAt: DateTime.now(),
    );

    state = [
      for (int i = 0; i < state.length; i++)
        if (i == index) updated else state[i],
    ];
    return null;
  }
}

final approvalsProvider =
    StateNotifierProvider<ApprovalsNotifier, List<ApprovalRequestModel>>((ref) {
  final api = ref.watch(apiClientProvider);
  ref.watch(authProvider);
  return ApprovalsNotifier(api);
});
