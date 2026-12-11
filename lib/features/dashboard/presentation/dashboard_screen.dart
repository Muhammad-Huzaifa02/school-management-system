import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/liquid_glass.dart';
import '../../../core/responsive/responsive_layout.dart';
import '../../auth/domain/user_model.dart';
import '../../auth/domain/user_role.dart';
import '../../auth/presentation/auth_provider.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (user == null) {
      return const Center(child: Text('Please sign in'));
    }

    final isMobile = ResponsiveLayout.isMobile(context);
    final isTablet = ResponsiveLayout.isTablet(context);

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 12.0 : (isTablet ? 18.0 : 24.0),
        vertical: isMobile ? 14.0 : 24.0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Welcome Header with Liquid Glass Card
          _buildWelcomeHeader(context, user, isDark),
          SizedBox(height: isMobile ? 14 : 20),

          // AI Assistant Card (Prominently displayed after Welcome Card on every user dashboard)
          _buildGovernedAIAssistantCard(context, user, isDark),
          SizedBox(height: isMobile ? 16 : 24),

          // Role-Specific Metrics Grid
          _buildMetricsSection(context, user, isDark),
          const SizedBox(height: 24),

          // Quick Actions
          _buildQuickActionShortcuts(context, user, isDark),
        ],
      ),
    );
  }

  Widget _buildWelcomeHeader(
      BuildContext context, UserModel user, bool isDark) {
    final isMobile = ResponsiveLayout.isMobile(context);
    return LiquidGlassContainer(
      borderRadius: 20,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      gradient: LinearGradient(
        colors: [
          user.role.color.withAlpha(isDark ? 30 : 20),
          isDark ? AppColors.darkGlassSurface : AppColors.lightGlassSurface,
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: user.role.color.withAlpha(35),
            child: Icon(user.role.icon, color: user.role.color, size: 28),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      'Welcome, ${user.name}',
                      style: TextStyle(
                        fontSize: isMobile ? 16 : 20,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                    ),
                    LiquidGlassBadge(
                      label: user.role.displayName,
                      color: user.role.color,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  user.role.description,
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.lightTextSecondary,
                  ),
                ),
              ],
            ),
          ),
          ],
      ),
    );
  }

  Widget _buildMetricsSection(
      BuildContext context, UserModel user, bool isDark) {
    final metrics = _getMetricsForRole(user.role);

    return LayoutBuilder(builder: (context, constraints) {
      final crossAxisCount = constraints.maxWidth > 1000
          ? 4
          : (constraints.maxWidth > 650 ? 2 : 1);

      return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: metrics.length,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          mainAxisExtent: 110,
        ),
        itemBuilder: (context, index) {
          final m = metrics[index];
          return LiquidGlassContainer(
            borderRadius: 16,
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: m.color.withAlpha(25),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(m.icon, color: m.color, size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          m.value,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        m.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: isDark
                              ? AppColors.darkTextSecondary
                              : AppColors.lightTextSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      );
    });
  }

  Widget _buildGovernedAIAssistantCard(
      BuildContext context, UserModel user, bool isDark) {
    return LiquidGlassContainer(
      borderRadius: 20,
      padding: const EdgeInsets.all(20),
      surfaceColor: AppColors.accent.withAlpha(isDark ? 30 : 15),
      borderColor: AppColors.accent.withAlpha(isDark ? 80 : 50),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.accent.withAlpha(40),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.auto_awesome_rounded,
                    color: AppColors.accent, size: 20),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'AI Assistant',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.accent,
                      ),
                    ),
                    Text(
                      'Role-Bounded Operational Intelligence',
                      style: TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            'Ask intelligent queries bounded strictly by your authority level (${user.role.displayName}):',
            style: const TextStyle(fontSize: 12),
          ),
          const SizedBox(height: 12),
          ..._getPromptsForRole(user.role).map((p) => _buildAIPromptChip(p)),
        ],
      ),
    );
  }

  List<String> _getPromptsForRole(UserRole role) {
    switch (role) {
      case UserRole.teacher:
        return [
          'Help me plan my Physics lesson for Grade 10',
          'Summarize pending student homework submissions',
          'Check today class attendance percentage',
        ];
      case UserRole.accountant:
        return [
          'Summarize monthly fee collection status in PKR',
          'Check pending unpaid challan count',
          'Review expense voucher approval thresholds',
        ];
      case UserRole.librarian:
      case UserRole.transportManager:
        return [
          'Check library overdue book circulation alerts',
          'Review active fleet bus route utilization',
          'Generate daily operational activity report',
        ];
      default:
        return [
          'Generate today\'s institutional operational summary',
          'Check fee recovery vs last month',
          'Highlight student attendance anomalies',
        ];
    }
  }

  Widget _buildAIPromptChip(String text) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(20),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.accent.withAlpha(30)),
      ),
      child: Row(
        children: [
          const Icon(Icons.chat_bubble_outline_rounded,
              size: 13, color: AppColors.accent),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
            ),
          ),
          const Icon(Icons.arrow_forward_rounded,
              size: 13, color: AppColors.accent),
        ],
      ),
    );
  }

  Widget _buildQuickActionShortcuts(
      BuildContext context, UserModel user, bool isDark) {
    final actions = _getActionsForRole(user.role);

    return LiquidGlassContainer(
      borderRadius: 20,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Quick Actions',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: actions.map((act) {
              return ElevatedButton.icon(
                onPressed: () {},
                icon: Icon(act.icon, size: 16),
                label: Text(act.title, style: const TextStyle(fontSize: 12)),
                style: ElevatedButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  List<_MetricItem> _getMetricsForRole(UserRole role) {
    return [
      const _MetricItem('1,420', 'Total Students', Icons.groups_rounded, AppColors.primaryLight),
      const _MetricItem('94.8%', 'Today\'s Attendance', Icons.how_to_reg_rounded, AppColors.success),
      const _MetricItem('PKR 4.85M', 'Fee Realization', Icons.account_balance_wallet_rounded, AppColors.accountantBadge),
      const _MetricItem('98.2%', 'Staff Presence', Icons.badge_rounded, AppColors.secondary),
    ];
  }

  List<_ActionItem> _getActionsForRole(UserRole role) {
    switch (role) {
      case UserRole.owner:
      case UserRole.principal:
        return [
          const _ActionItem('Approve Pending Requests', Icons.approval_rounded),
          const _ActionItem('Export Institutional Report', Icons.picture_as_pdf_rounded),
          const _ActionItem('Broadcast Announcement', Icons.campaign_rounded),
        ];
      case UserRole.vicePrincipal:
        return [
          const _ActionItem('Review Class Attendance', Icons.fact_check_rounded),
          const _ActionItem('Assign Substitution', Icons.swap_horiz_rounded),
          const _ActionItem('Campus Walk Report', Icons.checklist_rtl_rounded),
        ];
      case UserRole.teacher:
        return [
          const _ActionItem('Mark Class Attendance', Icons.check_circle_rounded),
          const _ActionItem('Post Homework Task', Icons.assignment_add),
          const _ActionItem('Enter Exam Marks', Icons.edit_note_rounded),
        ];
      case UserRole.accountant:
        return [
          const _ActionItem('Generate Fee Challan', Icons.receipt_long_rounded),
          const _ActionItem('Record Payment Voucher', Icons.payments_rounded),
          const _ActionItem('Print Day Book', Icons.print_rounded),
        ];
      case UserRole.admissionsOfficer:
        return [
          const _ActionItem('New Student Admission', Icons.person_add_rounded),
          const _ActionItem('Verify Documents', Icons.verified_user_rounded),
          const _ActionItem('Issue Admission Slip', Icons.badge_rounded),
        ];
      case UserRole.examinationController:
        return [
          const _ActionItem('Publish Date Sheet', Icons.calendar_month_rounded),
          const _ActionItem('Consolidate Marks', Icons.table_chart_rounded),
          const _ActionItem('Print Report Cards', Icons.print_rounded),
        ];
      case UserRole.librarian:
        return [
          const _ActionItem('Issue Book (Scan QR)', Icons.qr_code_scanner_rounded),
          const _ActionItem('Return Book', Icons.assignment_return_rounded),
          const _ActionItem('Add New Book Volume', Icons.add_box_rounded),
        ];
      case UserRole.transportManager:
        return [
          const _ActionItem('Track Active Routes', Icons.alt_route_rounded),
          const _ActionItem('Allocate Student Seat', Icons.airline_seat_recline_normal_rounded),
          const _ActionItem('Log Fuel & Maintenance', Icons.local_gas_station_rounded),
        ];
    }
  }
}

class _MetricItem {
  final String value;
  final String title;
  final IconData icon;
  final Color color;

  const _MetricItem(this.value, this.title, this.icon, this.color);
}

class _ActionItem {
  final String title;
  final IconData icon;

  const _ActionItem(this.title, this.icon);
}
