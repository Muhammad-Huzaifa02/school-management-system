import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/liquid_glass.dart';
import '../../../core/widgets/swiss_science_school_logo.dart';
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
          SizedBox(height: isMobile ? 16 : 24),

          // Role-Specific Metrics Grid
          _buildMetricsSection(context, user, isDark),
          const SizedBox(height: 28),

          // Main Interactive Workspace: 2-Column on Desktop
          if (ResponsiveLayout.isDesktop(context))
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
                  child: Column(
                    children: [
                      _buildRoleWorkArea(context, user, isDark),
                      const SizedBox(height: 24),
                      _buildRecentActivity(context, user, isDark),
                    ],
                  ),
                ),
                const SizedBox(width: 24),
                Expanded(
                  flex: 2,
                  child: Column(
                    children: [
                      _buildGovernedAIAssistantCard(context, user, isDark),
                      const SizedBox(height: 24),
                      _buildQuickActionShortcuts(context, user, isDark),
                    ],
                  ),
                ),
              ],
            )
          else ...[
            _buildRoleWorkArea(context, user, isDark),
            const SizedBox(height: 24),
            _buildGovernedAIAssistantCard(context, user, isDark),
            const SizedBox(height: 24),
            _buildQuickActionShortcuts(context, user, isDark),
            const SizedBox(height: 24),
            _buildRecentActivity(context, user, isDark),
          ],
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
          if (ResponsiveLayout.isDesktop(context)) ...[
            const SwissScienceSchoolLogo(size: 36, showText: false),
            const SizedBox(width: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.success.withAlpha(20),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.success.withAlpha(50)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.check_circle_rounded,
                      color: AppColors.success, size: 16),
                  SizedBox(width: 6),
                  Text(
                    'Campus Term: Active (2026-27)',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.success,
                    ),
                  ),
                ],
              ),
            ),
          ],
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

  Widget _buildRoleWorkArea(
      BuildContext context, UserModel user, bool isDark) {
    return LiquidGlassContainer(
      borderRadius: 20,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${user.role.displayName} Workspace Overview',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              TextButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.refresh_rounded, size: 16),
                label: const Text('Refresh'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildRoleSpecificDetails(user.role, isDark),
        ],
      ),
    );
  }

  Widget _buildRoleSpecificDetails(UserRole role, bool isDark) {
    switch (role) {
      case UserRole.owner:
      case UserRole.principal:
        return Column(
          children: [
            _buildInfoRow('Institution Status', 'Swiss Science School (Single Campus)', Icons.location_city_rounded),
            _buildInfoRow('Student Enrollment', '1,420 / 2,000 Capacity (71% Utilized)', Icons.people_outline),
            _buildInfoRow('Monthly Fee Realization', 'PKR 4,850,000 / 5,200,000 (93.2%)', Icons.monetization_on_outlined),
            _buildInfoRow('Overall Daily Attendance', '94.6% Students | 98.1% Teaching Staff', Icons.fact_check_outlined),
          ],
        );
      case UserRole.vicePrincipal:
        return Column(
          children: [
            _buildInfoRow('Active Classrooms', '42 Active Sections (Grade 1 - 10)', Icons.meeting_room_outlined),
            _buildInfoRow('Teacher Substitution Needed', '2 Teachers on approved casual leave', Icons.warning_amber_rounded),
            _buildInfoRow('Student Disciplinary Reports', '0 Critical Flags this week', Icons.security_rounded),
            _buildInfoRow('Supervision Rounds', 'Morning inspection logged at 08:15 AM', Icons.schedule_rounded),
          ],
        );
      case UserRole.teacher:
        return Column(
          children: [
            _buildInfoRow('My Assigned Classes', 'Grade 10-A (Physics), Grade 9-B (Science)', Icons.class_outlined),
            _buildInfoRow('Today\'s Attendance', 'Grade 10-A marked (38/40 Present)', Icons.check_circle_outline),
            _buildInfoRow('Pending Homework Reviews', '14 Submissions awaiting feedback', Icons.assignment_outlined),
            _buildInfoRow('Upcoming Assessments', 'Mid-Term Physics Paper due Nov 28', Icons.calendar_today_outlined),
          ],
        );
      case UserRole.accountant:
        return Column(
          children: [
            _buildInfoRow('Fee Challans Active', '1,420 Challans issued for Current Month', Icons.receipt_long_rounded),
            _buildInfoRow('Today\'s Over-the-Counter Vouchers', 'PKR 142,500 collected across 18 vouchers', Icons.payments_outlined),
            _buildInfoRow('Unpaid Dues Pipeline', '92 Challans awaiting clearing', Icons.timer_outlined),
            _buildInfoRow('Staff Payroll Status', 'November Payroll Draft ready for Owner approval', Icons.request_quote_outlined),
          ],
        );
      case UserRole.admissionsOfficer:
        return Column(
          children: [
            _buildInfoRow('New Inquiries This Week', '46 Prospective Applicant Inquiries', Icons.contact_support_outlined),
            _buildInfoRow('Applications Under Review', '18 Verification Pending', Icons.hourglass_top_rounded),
            _buildInfoRow('Confirmed Registrations', '32 Students enrolled for upcoming session', Icons.how_to_reg_outlined),
            _buildInfoRow('Quota Availability', 'Primary: 45 seats | Secondary: 28 seats', Icons.event_seat_outlined),
          ],
        );
      case UserRole.examinationController:
        return Column(
          children: [
            _buildInfoRow('Active Examination Term', 'Mid-Term Examinations 2026', Icons.grading_rounded),
            _buildInfoRow('Marks Submission Rate', '28 / 34 Sections finalized marks', Icons.done_all_rounded),
            _buildInfoRow('Grade Distribution', '32% A+, 44% A, 18% B, 6% C', Icons.bar_chart_rounded),
            _buildInfoRow('Report Card Printing', 'Awaiting Principal final sign-off', Icons.print_outlined),
          ],
        );
      case UserRole.librarian:
        return Column(
          children: [
            _buildInfoRow('Library Holdings', '14,250 Cataloged Volumes with Barcodes', Icons.library_books_rounded),
            _buildInfoRow('Books Currently Issued', '342 Books in circulation', Icons.import_contacts_rounded),
            _buildInfoRow('Overdue Books', '14 Returns past due (Notifications sent)', Icons.notification_important_outlined),
            _buildInfoRow('New Acquisitions', '65 Reference manuals processed', Icons.bookmark_add_outlined),
          ],
        );
      case UserRole.transportManager:
        return Column(
          children: [
            _buildInfoRow('Active Fleet Status', '12 Buses operational | 0 under maintenance', Icons.directions_bus_filled_rounded),
            _buildInfoRow('Total Commuters', '480 Students & 24 Staff allocated', Icons.pin_drop_outlined),
            _buildInfoRow('Active Routes', '8 Morning & Afternoon transit corridors', Icons.alt_route_rounded),
            _buildInfoRow('Fleet Fuel & Fitness', 'All vehicles verified compliant for Nov', Icons.local_gas_station_rounded),
          ],
        );
    }
  }

  Widget _buildInfoRow(String title, String subtitle, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.primaryLight),
          const SizedBox(width: 12),
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          ),
          const Spacer(),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      ),
    );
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
                      'Governed AI Sentinel',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.accent,
                      ),
                    ),
                    Text(
                      'Role-Bounded Intelligence',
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
          _buildAIPromptChip('Generate today\'s operational summary'),
          _buildAIPromptChip('Check fee recovery vs last month'),
          _buildAIPromptChip('Highlight student attendance anomalies'),
        ],
      ),
    );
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

  Widget _buildRecentActivity(
      BuildContext context, UserModel user, bool isDark) {
    return LiquidGlassContainer(
      borderRadius: 20,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Audit & Operational Feed',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          _buildActivityItem('Student Admission #2026-104 verified by Admissions Officer', '12 mins ago'),
          _buildActivityItem('Fee Challan #CH-8842 payment recorded (PKR 8,500)', '35 mins ago'),
          _buildActivityItem('Daily Attendance closed for Section 10-A by M. Naveed', '1 hr ago'),
          _buildActivityItem('Library fine cleared: Barcode #BK-4912', '2 hrs ago'),
        ],
      ),
    );
  }

  Widget _buildActivityItem(String message, String time) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 4),
            child: Icon(Icons.circle, size: 7, color: AppColors.primaryLight),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
            ),
          ),
          Text(
            time,
            style: const TextStyle(fontSize: 11, color: Colors.grey),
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
