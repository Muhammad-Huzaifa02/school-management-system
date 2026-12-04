import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/settings/app_settings_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/liquid_glass.dart';
import '../../auth/domain/user_role.dart';
import '../../auth/presentation/auth_provider.dart';
import '../domain/approval_request_model.dart';
import 'approvals_provider.dart';

class ApprovalsScreen extends ConsumerStatefulWidget {
  const ApprovalsScreen({super.key});

  @override
  ConsumerState<ApprovalsScreen> createState() => _ApprovalsScreenState();
}

class _ApprovalsScreenState extends ConsumerState<ApprovalsScreen> {
  ApprovalDecisionStatus? _filterStatus = ApprovalDecisionStatus.pending;

  @override
  Widget build(BuildContext context) {
    final approvals = ref.watch(approvalsProvider);
    final user = ref.watch(authProvider).user;
    final config = ref.watch(schoolConfigProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final pendingCount =
        approvals.where((a) => a.status == ApprovalDecisionStatus.pending).length;
    final filtered = _filterStatus == null
        ? approvals
        : approvals.where((a) => a.status == _filterStatus).toList();

    final currencyFormat = NumberFormat('#,##0');

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      config.tr(
                        'Centralized Approval Engine',
                        'مرکزی منظوری کا نظام',
                      ),
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Hierarchical sign-offs with PKR ${currencyFormat.format(config.expenseOwnerThresholdPkr)} Owner Threshold & Audit Enforcement',
                      style: TextStyle(
                        fontSize: 13,
                        color: isDark
                            ? AppColors.darkTextSecondary
                            : AppColors.lightTextSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              LiquidGlassBadge(
                label: '$pendingCount Pending',
                color: pendingCount > 0 ? AppColors.warning : AppColors.success,
                icon: Icons.rule_folder_rounded,
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Filter Chips
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _FilterChipPill(
                label: 'All (${approvals.length})',
                selected: _filterStatus == null,
                onTap: () => setState(() => _filterStatus = null),
              ),
              ...ApprovalDecisionStatus.values.map((s) {
                final count = approvals.where((a) => a.status == s).length;
                return _FilterChipPill(
                  label: '${s.displayName} ($count)',
                  selected: _filterStatus == s,
                  color: s.color,
                  onTap: () => setState(() => _filterStatus = s),
                );
              }),
            ],
          ),
          const SizedBox(height: 20),

          // Requests List
          if (filtered.isEmpty)
            LiquidGlassCard(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Center(
                  child: Column(
                    children: [
                      Icon(Icons.verified_rounded,
                          size: 48, color: AppColors.success.withAlpha(180)),
                      const SizedBox(height: 12),
                      const Text(
                        'No workflow requests matching this filter',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              ),
            )
          else
            ...filtered.map((item) {
              final canAct = user != null &&
                  item.status == ApprovalDecisionStatus.pending &&
                  (user.role == UserRole.owner || user.role == item.assignedRole);

              return Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: LiquidGlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          LiquidGlassBadge(
                            label: item.requestCode,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 8),
                          LiquidGlassBadge(
                            label: item.module,
                            color: AppColors.accent,
                          ),
                          const Spacer(),
                          LiquidGlassBadge(
                            label: item.status.displayName,
                            color: item.status.color,
                            icon: item.status.icon,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        item.title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        item.description,
                        style: TextStyle(
                          fontSize: 13,
                          color: isDark
                              ? AppColors.darkTextSecondary
                              : AppColors.lightTextSecondary,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 16,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          _MetaTag(
                            icon: Icons.person_outline_rounded,
                            label: 'Requested by ${item.requestedByName}',
                          ),
                          _MetaTag(
                            icon: item.assignedRole.icon,
                            label:
                                'Required Authority: ${item.assignedRole.displayName}',
                            color: item.assignedRole.color,
                          ),
                          if (item.amountPkr != null)
                            _MetaTag(
                              icon: Icons.payments_rounded,
                              label:
                                  'Amount: PKR ${currencyFormat.format(item.amountPkr)}',
                              color: item.amountPkr! >=
                                      config.expenseOwnerThresholdPkr
                                  ? AppColors.error
                                  : AppColors.primary,
                            ),
                        ],
                      ),
                      if (item.decisionComment != null) ...[
                        const Divider(height: 24),
                        Row(
                          children: [
                            Icon(item.status.icon,
                                size: 16, color: item.status.color),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '${item.decisionByName}: "${item.decisionComment}"',
                                style: const TextStyle(
                                    fontSize: 12, fontWeight: FontWeight.w600),
                              ),
                            ),
                          ],
                        ),
                      ],
                      if (item.status == ApprovalDecisionStatus.pending) ...[
                        const Divider(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            if (!canAct)
                              Text(
                                'Locked: Requires ${item.assignedRole.displayName} or Owner',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.warning,
                                ),
                              )
                            else ...[
                              OutlinedButton.icon(
                                onPressed: () =>
                                    _openDecisionDialog(item, false),
                                icon: const Icon(Icons.close_rounded,
                                    size: 16, color: AppColors.error),
                                label: const Text('Reject',
                                    style: TextStyle(color: AppColors.error)),
                              ),
                              const SizedBox(width: 10),
                              ElevatedButton.icon(
                                onPressed: () =>
                                    _openDecisionDialog(item, true),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.success,
                                ),
                                icon: const Icon(Icons.check_rounded, size: 16),
                                label: const Text('Authorize & Approve'),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }

  Future<void> _openDecisionDialog(
      ApprovalRequestModel item, bool approve) async {
    final commentController = TextEditingController();
    final user = ref.read(authProvider).user;
    if (user == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(approve
            ? 'Authorize ${item.requestCode}'
            : 'Reject ${item.requestCode}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(item.title,
                style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            TextField(
              controller: commentController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: approve
                    ? 'Approval Remarks (Optional)'
                    : 'Rejection Reason (Required)',
                hintText: 'Logged permanently in the immutable Audit Trail',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: approve ? AppColors.success : AppColors.error,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(approve ? 'Confirm Approval' : 'Confirm Rejection'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final err = await ref.read(approvalsProvider.notifier).decide(
            id: item.id,
            approve: approve,
            comment: commentController.text.trim(),
            actor: user,
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              err ??
                  '${item.requestCode} ${approve ? 'approved' : 'rejected'} and logged to Audit Trail.',
            ),
            backgroundColor: err != null
                ? AppColors.error
                : (approve ? AppColors.success : AppColors.warning),
          ),
        );
      }
    }
    commentController.dispose();
  }
}

class _FilterChipPill extends StatelessWidget {
  final String label;
  final bool selected;
  final Color? color;
  final VoidCallback onTap;

  const _FilterChipPill({
    required this.label,
    required this.selected,
    this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.primary;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? c : c.withAlpha(20),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: c.withAlpha(selected ? 255 : 80)),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : c,
          ),
        ),
      ),
    );
  }
}

class _MetaTag extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? color;

  const _MetaTag({required this.icon, required this.label, this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: color ?? Colors.grey),
        const SizedBox(width: 5),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }
}
