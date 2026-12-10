import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/responsive/responsive_layout.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/liquid_glass.dart';
import '../../auth/domain/user_role.dart';
import '../../auth/presentation/auth_provider.dart';
import '../domain/fee_challan_model.dart';
import 'finance_provider.dart';
import 'fee_challan_dialog.dart';
import 'record_payment_dialog.dart';
import 'record_expense_dialog.dart';

class FinanceScreen extends ConsumerStatefulWidget {
  const FinanceScreen({super.key});

  @override
  ConsumerState<FinanceScreen> createState() => _FinanceScreenState();
}

class _FinanceScreenState extends ConsumerState<FinanceScreen>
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
    final financeState = ref.watch(financeProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final canRecordExpense = authUser?.role == UserRole.accountant ||
        authUser?.role == UserRole.principal ||
        authUser?.role == UserRole.owner;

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
                      'Fees & Financial Management',
                      style: TextStyle(
                        fontSize: isMobile ? 18 : 22,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '3-copy fee challans, collections, day book ledger & multi-tier approvals',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark
                            ? AppColors.darkTextSecondary
                            : AppColors.lightTextSecondary,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 2,
                    ),
                  ],
                ),
                if (canRecordExpense)
                  ElevatedButton.icon(
                    onPressed: () => RecordExpenseDialog.show(context),
                    icon: const Icon(Icons.add_card_rounded, size: 16),
                    label: const Text('Record Expense Voucher'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.accountantBadge,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 20),

            // Top Financial Metrics Grid
            _buildFinancialOverview(context, financeState, isDark),
            const SizedBox(height: 20),

            // Tabs
            LiquidGlassContainer(
              borderRadius: 14,
              padding: const EdgeInsets.all(6),
              child: TabBar(
                controller: _tabController,
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                dividerColor: Colors.transparent,
                indicatorSize: TabBarIndicatorSize.tab,
                indicator: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: AppColors.primaryLight.withAlpha(isDark ? 60 : 35),
                  border: Border.all(
                    color: AppColors.primaryLight.withAlpha(100),
                  ),
                ),
                labelColor: isDark ? Colors.white : AppColors.primary,
                unselectedLabelColor: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.lightTextSecondary,
                labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                tabs: const [
                  Tab(icon: Icon(Icons.receipt_long_rounded, size: 18), text: 'Fee Challans & Collection'),
                  Tab(icon: Icon(Icons.account_balance_wallet_rounded, size: 18), text: 'Expense Ledger & Approvals'),
                  Tab(icon: Icon(Icons.menu_book_rounded, size: 18), text: 'Day Book & Audit Trail'),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Tab Views
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildChallansTab(context, financeState, isDark),
                  _buildExpensesTab(context, financeState, authUser, isDark),
                  _buildDayBookTab(context, financeState, isDark),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFinancialOverview(
    BuildContext context,
    FinanceState state,
    bool isDark,
  ) {
    return Row(
      children: [
        Expanded(
          child: _buildStatTile(
            'Total Collections',
            'PKR ${state.totalCollected.toInt()}',
            Icons.account_balance_rounded,
            AppColors.success,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: _buildStatTile(
            'Outstanding Dues',
            'PKR ${state.totalOutstanding.toInt()}',
            Icons.pending_actions_rounded,
            AppColors.warning,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: _buildStatTile(
            'Approved Expenses',
            'PKR ${state.totalExpenses.toInt()}',
            Icons.receipt_rounded,
            AppColors.error,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: _buildStatTile(
            'Net Cash Flow',
            'PKR ${state.netCashFlow.toInt()}',
            Icons.trending_up_rounded,
            AppColors.primaryLight,
          ),
        ),
      ],
    );
  }

  Widget _buildStatTile(
    String label,
    String val,
    IconData icon,
    Color color,
  ) {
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
              Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildChallansTab(
    BuildContext context,
    FinanceState state,
    bool isDark,
  ) {
    final challans = state.filteredChallans;

    return Column(
      children: [
        // Search & Filter
        Row(
          children: [
            Expanded(
              child: TextField(
                onChanged: (val) =>
                    ref.read(financeProvider.notifier).setSearchQuery(val),
                decoration: const InputDecoration(
                  hintText: 'Search by Student Name, Challan #, or Roll #...',
                  prefixIcon: Icon(Icons.search_rounded, size: 20),
                  isDense: true,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E293B) : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isDark ? AppColors.darkGlassBorder : AppColors.lightGlassBorder,
                ),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<ChallanStatus?>(
                  value: state.statusFilter,
                  hint: const Text('All Statuses'),
                  items: [
                    const DropdownMenuItem(value: null, child: Text('All Statuses')),
                    ...ChallanStatus.values.map(
                      (s) => DropdownMenuItem(value: s, child: Text(s.displayName)),
                    ),
                  ],
                  onChanged: (val) =>
                      ref.read(financeProvider.notifier).setStatusFilter(val),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // List of Challans
        Expanded(
          child: ListView.separated(
            itemCount: challans.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final ch = challans[index];
              return LiquidGlassContainer(
                borderRadius: 16,
                padding: const EdgeInsets.all(18),
                onTap: () => FeeChallanDialog.show(context, ch),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: ch.status.color.withAlpha(20),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(Icons.receipt_rounded, color: ch.status.color, size: 22),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      flex: 3,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(ch.studentName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                          const SizedBox(height: 2),
                          Text(
                            '${ch.challanNumber}  •  ${ch.rollNumber}  •  ${ch.grade}-${ch.section}',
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
                          Text('PKR ${ch.totalPayable.toInt()}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                          Text('Due: ${ch.dueDate}', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                        ],
                      ),
                    ),
                    LiquidGlassBadge(label: ch.status.displayName, color: ch.status.color),
                    const SizedBox(width: 12),
                    if (ch.status == ChallanStatus.unpaid || ch.status == ChallanStatus.overdue)
                      ElevatedButton(
                        onPressed: () => RecordPaymentDialog.show(context, ch),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          backgroundColor: AppColors.success,
                        ),
                        child: const Text('Record Payment', style: TextStyle(fontSize: 12)),
                      )
                    else
                      OutlinedButton(
                        onPressed: () => FeeChallanDialog.show(context, ch),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        ),
                        child: const Text('View Challan', style: TextStyle(fontSize: 12)),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildExpensesTab(
    BuildContext context,
    FinanceState state,
    dynamic authUser,
    bool isDark,
  ) {
    final expenses = state.expenses;
    final isOwner = authUser?.role == UserRole.owner;

    return ListView.separated(
      itemCount: expenses.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final exp = expenses[index];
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
                      color: AppColors.error.withAlpha(20),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      exp.voucherNumber,
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.error),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      exp.title,
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                  ),
                  Text(
                    'PKR ${exp.amount.toInt()}',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.error),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                'Category: ${exp.category}  •  Date: ${exp.date}  •  Recorded by: ${exp.recordedBy}',
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                ),
              ),
              if (exp.notes != null) ...[
                const SizedBox(height: 6),
                Text(
                  'Notes: ${exp.notes}',
                  style: const TextStyle(fontSize: 11, fontStyle: FontStyle.italic, color: Colors.grey),
                ),
              ],
              const SizedBox(height: 14),
              const Divider(),
              const SizedBox(height: 8),

              // Multi-Tier Approval Statuses
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const LiquidGlassBadge(label: 'Principal Verified', color: AppColors.success, icon: Icons.check_circle_rounded),
                      const SizedBox(width: 10),
                      if (exp.requiresOwnerApproval)
                        exp.isApprovedByOwner
                            ? const LiquidGlassBadge(label: 'Owner Approved', color: AppColors.ownerBadge, icon: Icons.verified_rounded)
                            : const LiquidGlassBadge(label: 'Owner Approval Pending (>= 50k)', color: AppColors.warning, icon: Icons.pending_actions_rounded),
                    ],
                  ),
                  if (exp.requiresOwnerApproval && !exp.isApprovedByOwner && isOwner)
                    ElevatedButton.icon(
                      onPressed: () {
                        ref.read(financeProvider.notifier).approveExpenseByOwner(exp.id);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Expenditure of PKR ${exp.amount.toInt()} approved by Owner.'),
                            backgroundColor: AppColors.ownerBadge,
                          ),
                        );
                      },
                      icon: const Icon(Icons.approval_rounded, size: 16),
                      label: const Text('Grant Owner Approval'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.ownerBadge,
                      ),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDayBookTab(
    BuildContext context,
    FinanceState state,
    bool isDark,
  ) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LiquidGlassContainer(
            borderRadius: 20,
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Daily Reconciliation & Cash Book (Swiss Science School)',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 14),
                _buildReconciliationRow('Opening Balance (Current Session)', 'PKR 1,250,000', isBold: false),
                _buildReconciliationRow('Total Fee Vouchers Realized (+)', 'PKR ${state.totalCollected.toInt()}', color: AppColors.success),
                _buildReconciliationRow('Institutional Expenditures (-)', 'PKR ${state.totalExpenses.toInt()}', color: AppColors.error),
                const Divider(height: 20),
                _buildReconciliationRow('Closing Cash Balance', 'PKR ${(1250000 + state.netCashFlow).toInt()}', isBold: true),
              ],
            ),
          ),
          const SizedBox(height: 20),

          const Text(
            'Audited Financial Transactions (SRS Traceability)',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          _buildAuditRow('Fee Challan #CH-2026-1401 payment verified via Bank (PKR 8,200)', 'Today at 10:14 AM'),
          _buildAuditRow('Over-the-counter Cash receipt #RCP-8854 cleared (PKR 8,200)', 'Today at 09:30 AM'),
          _buildAuditRow('Voucher #EXP-2026-091 submitted for Owner high-value authorization', 'Yesterday at 04:15 PM'),
        ],
      ),
    );
  }

  Widget _buildReconciliationRow(String title, String val, {bool isBold = false, Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.w500, fontSize: 13)),
          Text(
            val,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAuditRow(String text, String time) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          const Icon(Icons.circle, size: 8, color: AppColors.primaryLight),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500))),
          Text(time, style: const TextStyle(fontSize: 11, color: Colors.grey)),
        ],
      ),
    );
  }
}
