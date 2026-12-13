import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/responsive/responsive_layout.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/liquid_glass.dart';
import '../../auth/domain/user_role.dart';
import '../../auth/presentation/auth_provider.dart';
import '../domain/staff_model.dart';
import '../domain/leave_application_model.dart';
import 'staff_provider.dart';
import 'payslip_dialog.dart';
import 'apply_leave_dialog.dart';
import 'add_user_account_dialog.dart';

class StaffScreen extends ConsumerStatefulWidget {
  const StaffScreen({super.key});

  @override
  ConsumerState<StaffScreen> createState() => _StaffScreenState();
}

class _StaffScreenState extends ConsumerState<StaffScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authUser = ref.watch(authProvider).user;
    final staffState = ref.watch(staffProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final isMobile = ResponsiveLayout.isMobile(context);
    final isTablet = ResponsiveLayout.isTablet(context);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: isMobile ? 12.0 : (isTablet ? 18.0 : 24.0),
          vertical: isMobile ? 12.0 : 20.0,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Screen Header
            Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Staff Management & Payroll',
                      style: TextStyle(
                        fontSize: isMobile ? 18 : 22,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ElevatedButton.icon(
                      onPressed: () => AddUserAccountDialog.show(context),
                      icon: const Icon(Icons.person_add_alt_1_rounded, size: 16),
                      label: const Text('Add User Account'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => ApplyLeaveDialog.show(context),
                      icon: const Icon(Icons.event_busy_rounded, size: 16),
                      label: const Text('Apply for Leave'),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Metrics Bar
            Row(
              children: [
                Expanded(
                  child: _buildMetricTile(
                    'Active Faculty',
                    '${staffState.staffList.length} Teachers',
                    Icons.groups_rounded,
                    AppColors.primaryLight,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: _buildMetricTile(
                    'Monthly Payroll',
                    'PKR ${staffState.totalMonthlyPayroll.toInt()}',
                    Icons.account_balance_wallet_rounded,
                    AppColors.secondary,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: _buildMetricTile(
                    'Staff on Leave',
                    '${staffState.facultyOnLeaveCount} Faculty',
                    Icons.event_busy_rounded,
                    AppColors.warning,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: _buildMetricTile(
                    'Staff Presence Rate',
                    '98.2%',
                    Icons.how_to_reg_rounded,
                    AppColors.success,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Tabs with Sliding Pill Animation
            LiquidGlassContainer(
              borderRadius: 16,
              padding: const EdgeInsets.all(4),
              child: TabBar(
                controller: _tabController,
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                dividerColor: Colors.transparent,
                indicatorSize: TabBarIndicatorSize.tab,
                indicator: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: AppColors.primary,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withAlpha(90),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                labelColor: Colors.white,
                unselectedLabelColor: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.lightTextSecondary,
                labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13),
                tabs: [
                  Tab(icon: const Icon(Icons.badge_rounded, size: 18), text: 'Faculty Directory (${staffState.staffList.length})'),
                  Tab(icon: const Icon(Icons.event_available_rounded, size: 18), text: 'Leave Management (${staffState.leaves.length})'),
                  Tab(icon: const Icon(Icons.payments_rounded, size: 18), text: 'Monthly Payroll (${staffState.payroll.length})'),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Tab Views
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildStaffDirectoryTab(context, staffState, isDark),
                  _buildLeavesTab(context, staffState, authUser, isDark),
                  _buildPayrollTab(context, staffState, authUser, isDark),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricTile(String title, String val, IconData icon, Color color) {
    return LiquidGlassContainer(
      borderRadius: 16,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withAlpha(20),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(val, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
              Text(title, style: const TextStyle(fontSize: 11, color: Colors.grey)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStaffDirectoryTab(
    BuildContext context,
    StaffState state,
    bool isDark,
  ) {
    final staff = state.filteredStaff;

    return Column(
      children: [
        TextField(
          onChanged: (val) => ref.read(staffProvider.notifier).setSearchQuery(val),
          decoration: const InputDecoration(
            hintText: 'Search by Faculty Name, ID, Department, or Designation...',
            prefixIcon: Icon(Icons.search_rounded, size: 20),
            isDense: true,
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: ListView.separated(
            itemCount: staff.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final member = staff[index];
              return LiquidGlassContainer(
                borderRadius: 16,
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: AppColors.secondary.withAlpha(30),
                      child: Text(
                        member.fullName.substring(0, 1),
                        style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.secondary, fontSize: 16),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 3,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(member.fullName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                          const SizedBox(height: 2),
                          Text(
                            '${member.staffId}  •  ${member.designation}',
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                            ),
                          ),
                          Text(
                            'Qualification: ${member.qualification}',
                            style: const TextStyle(fontSize: 11, color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(member.department, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                          Text(member.phone, style: const TextStyle(fontSize: 11, color: Colors.grey)),
                        ],
                      ),
                    ),
                    LiquidGlassBadge(label: member.status.displayName, color: member.status.color),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildLeavesTab(
    BuildContext context,
    StaffState state,
    dynamic authUser,
    bool isDark,
  ) {
    final leaves = state.leaves;
    final isVP = authUser?.role == UserRole.vicePrincipal;
    final isPrincipalOrOwner = authUser?.role == UserRole.principal || authUser?.role == UserRole.owner;

    return ListView.separated(
      itemCount: leaves.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final lv = leaves[index];
        return LiquidGlassContainer(
          borderRadius: 16,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.warning.withAlpha(20),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      lv.leaveType,
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.warning),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(lv.staffName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  const SizedBox(width: 8),
                  Text('(${lv.staffId})', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                  const Spacer(),
                  LiquidGlassBadge(label: lv.status.displayName, color: lv.status.color),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                'Leave Period: ${lv.startDate} to ${lv.endDate}',
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
              const SizedBox(height: 4),
              Text(
                'Reason: "${lv.reason}"',
                style: TextStyle(
                  fontSize: 12,
                  fontStyle: FontStyle.italic,
                  color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                ),
              ),
              const SizedBox(height: 14),
              const Divider(),
              const SizedBox(height: 8),

              // Multi-Tier Approvals
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      lv.isApprovedByVP
                          ? const LiquidGlassBadge(label: 'VP Endorsed', color: AppColors.success, icon: Icons.check_circle_rounded)
                          : const LiquidGlassBadge(label: 'Pending VP Endorsement', color: AppColors.warning, icon: Icons.pending_rounded),
                      const SizedBox(width: 10),
                      lv.isApprovedByPrincipal
                          ? const LiquidGlassBadge(label: 'Principal Approved', color: AppColors.secondary, icon: Icons.verified_rounded)
                          : const LiquidGlassBadge(label: 'Pending Principal Sign', color: AppColors.warning, icon: Icons.pending_rounded),
                    ],
                  ),
                  Row(
                    children: [
                      if (!lv.isApprovedByVP && (isVP || isPrincipalOrOwner))
                        ElevatedButton.icon(
                          onPressed: () {
                            ref.read(staffProvider.notifier).approveLeaveByVP(lv.id);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Leave request endorsed by Vice Principal.'),
                                backgroundColor: AppColors.info,
                              ),
                            );
                          },
                          icon: const Icon(Icons.check_rounded, size: 16),
                          label: const Text('Endorse (VP)'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            backgroundColor: AppColors.info,
                          ),
                        ),
                      if (lv.isApprovedByVP && !lv.isApprovedByPrincipal && isPrincipalOrOwner) ...[
                        const SizedBox(width: 8),
                        ElevatedButton.icon(
                          onPressed: () {
                            ref.read(staffProvider.notifier).approveLeaveByPrincipal(lv.id);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Leave officially granted by Principal.'),
                                backgroundColor: AppColors.success,
                              ),
                            );
                          },
                          icon: const Icon(Icons.approval_rounded, size: 16),
                          label: const Text('Grant Approval (Principal)'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            backgroundColor: AppColors.success,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPayrollTab(
    BuildContext context,
    StaffState state,
    dynamic authUser,
    bool isDark,
  ) {
    final payrollList = state.payroll;
    final isOwner = authUser?.role == UserRole.owner;

    return ListView.separated(
      itemCount: payrollList.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final pr = payrollList[index];
        return LiquidGlassContainer(
          borderRadius: 18,
          padding: const EdgeInsets.all(20),
          onTap: () => PayslipDialog.show(context, pr),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.secondary.withAlpha(25),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.payments_rounded, color: AppColors.secondary, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(pr.staffName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    const SizedBox(height: 2),
                    Text(
                      '${pr.staffId}  •  ${pr.designation}  •  ${pr.department}',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'PKR ${pr.netDisbursed.toInt()}',
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: AppColors.success),
                    ),
                    Text('Month: ${pr.monthYear}', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                  ],
                ),
              ),
              if (pr.isApprovedByOwner)
                const LiquidGlassBadge(label: 'Owner Disbursed', color: AppColors.ownerBadge, icon: Icons.verified_rounded)
              else ...[
                if (isOwner)
                  ElevatedButton(
                    onPressed: () {
                      ref.read(staffProvider.notifier).approvePayrollByOwner(pr.id);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Disbursal for ${pr.staffName} authorized by Owner.'),
                          backgroundColor: AppColors.ownerBadge,
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      backgroundColor: AppColors.ownerBadge,
                    ),
                    child: const Text('Authorize Disbursal', style: TextStyle(fontSize: 11)),
                  )
                else
                  const LiquidGlassBadge(label: 'Pending Owner Release', color: AppColors.warning, icon: Icons.pending_actions_rounded),
              ],
              const SizedBox(width: 12),
              const Icon(Icons.chevron_right_rounded, size: 20, color: Colors.grey),
            ],
          ),
        );
      },
    );
  }
}
