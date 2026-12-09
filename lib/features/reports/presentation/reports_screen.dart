import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../../../core/responsive/responsive_layout.dart';
import '../../../core/settings/app_settings_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/liquid_glass.dart';
import '../../approvals/domain/approval_request_model.dart';
import '../../approvals/presentation/approvals_provider.dart';
import '../../finance/domain/fee_challan_model.dart';
import '../../finance/presentation/finance_provider.dart';
import '../../library/presentation/library_provider.dart';
import '../../staff/presentation/staff_provider.dart';
import '../../students/presentation/students_provider.dart';
import '../../transport/presentation/transport_provider.dart';

class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final students = ref.watch(studentsProvider).students;
    final challans = ref.watch(financeProvider).challans;
    final expenses = ref.watch(financeProvider).expenses;
    final staff = ref.watch(staffProvider).staffList;
    final books = ref.watch(libraryProvider).books;
    final routes = ref.watch(transportProvider).routes;
    final approvals = ref.watch(approvalsProvider);
    final config = ref.watch(schoolConfigProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pkr = NumberFormat('#,##0');

    final totalInvoiced =
        challans.fold<double>(0, (sum, c) => sum + c.totalPayable);
    final totalCollected = challans
        .where((c) => c.status == ChallanStatus.paid)
        .fold<double>(0, (sum, c) => sum + c.totalPayable);
    final totalExpenses =
        expenses.fold<double>(0, (sum, e) => sum + e.amount);
    final recoveryPct =
        totalInvoiced > 0 ? (totalCollected / totalInvoiced) * 100 : 0.0;
    final pendingApprovals = approvals
        .where((a) => a.status == ApprovalDecisionStatus.pending)
        .length;

    final monthlySeries = const [
      _MonthlyFinanceBar('Oct', 4.65, 1.92, 93.4),
      _MonthlyFinanceBar('Nov', 4.82, 2.05, 94.1),
      _MonthlyFinanceBar('Dec', 4.51, 1.89, 91.8),
      _MonthlyFinanceBar('Jan', 5.10, 2.15, 94.6),
      _MonthlyFinanceBar('Feb', 5.25, 2.08, 95.2),
      _MonthlyFinanceBar('Mar', 5.42, 2.19, 94.8),
    ];

    final isMobile = ResponsiveLayout.isMobile(context);
    final isTablet = ResponsiveLayout.isTablet(context);

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 12.0 : (isTablet ? 18.0 : 24.0),
        vertical: isMobile ? 12.0 : 20.0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Wrap(
            spacing: 12,
            runSpacing: 12,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    config.tr(
                      'Institutional Reporting & Analytics',
                      'ادارہ جاتی رپورٹس اور تجزیات',
                    ),
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Executive Financial, Academic & Operational Intelligence • Session ${config.academicSession}',
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.lightTextSecondary,
                    ),
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  OutlinedButton.icon(
                    onPressed: () {
                      final csvBuffer = StringBuffer(
                        'ChallanNumber,StudentName,Class,Month,AmountPKR,Status\n',
                      );
                      for (final c in challans) {
                        csvBuffer.writeln(
                          '"${c.challanNumber}","${c.studentName}","${c.grade}-${c.section}","${c.monthYear}",${c.totalPayable},"${c.status.displayName}"',
                        );
                      }
                      Clipboard.setData(
                          ClipboardData(text: csvBuffer.toString()));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                              'Fee Ledger CSV copied to clipboard (ready for Excel).'),
                          backgroundColor: AppColors.success,
                        ),
                      );
                    },
                    icon: const Icon(Icons.table_view_rounded, size: 18),
                    label: const Text('Copy CSV Ledger'),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton.icon(
                    onPressed: () => _exportExecutivePdf(
                      schoolName: config.schoolName,
                      session: config.academicSession,
                      studentCount: students.length,
                      staffCount: staff.length,
                      totalInvoiced: totalInvoiced,
                      totalCollected: totalCollected,
                      totalExpenses: totalExpenses,
                      recoveryPct: recoveryPct,
                      booksCount: books.length,
                      routesCount: routes.length,
                    ),
                    icon: const Icon(Icons.picture_as_pdf_rounded, size: 18),
                    label: const Text('Export Executive PDF'),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),

          // KPI Summary Cards
          LayoutBuilder(
            builder: (ctx, constraints) {
              final cols = constraints.maxWidth > 950
                  ? 4
                  : constraints.maxWidth > 600
                      ? 2
                      : 1;
              return GridView.count(
                crossAxisCount: cols,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                childAspectRatio: cols == 1 ? 3.0 : 2.1,
                children: [
                  _KpiTile(
                    title: 'Fee Recovery Rate',
                    value: '${recoveryPct.toStringAsFixed(1)}%',
                    subtitle:
                        'PKR ${pkr.format(totalCollected)} / ${pkr.format(totalInvoiced)}',
                    icon: Icons.pie_chart_rounded,
                    color: AppColors.success,
                  ),
                  _KpiTile(
                    title: 'Net Institutional Surplus',
                    value: 'PKR ${pkr.format(totalCollected - totalExpenses)}',
                    subtitle: 'Expenses: PKR ${pkr.format(totalExpenses)}',
                    icon: Icons.account_balance_rounded,
                    color: AppColors.primary,
                  ),
                  _KpiTile(
                    title: 'Active Enrollment & Faculty',
                    value: '${students.length} / ${staff.length}',
                    subtitle: 'Students Enrolled / Active Staff',
                    icon: Icons.groups_rounded,
                    color: AppColors.accent,
                  ),
                  _KpiTile(
                    title: 'Campus Assets & Governance',
                    value: '$pendingApprovals Pending',
                    subtitle:
                        '${books.length} Library Titles • ${routes.length} Bus Routes',
                    icon: Icons.shield_rounded,
                    color: AppColors.warning,
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 24),

          // Visual Charts Row
          LayoutBuilder(
            builder: (ctx, constraints) {
              final wide = constraints.maxWidth > 860;
              final revenueCard = LiquidGlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.bar_chart_rounded,
                            color: AppColors.primary, size: 20),
                        SizedBox(width: 8),
                        Text(
                          '6-Month Revenue vs Expenses (PKR Millions)',
                          style: TextStyle(
                              fontSize: 15, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      height: 200,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: monthlySeries.map((m) {
                          return Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  _ChartBar(
                                    height: (m.revenueM / 6.0) * 145,
                                    color: AppColors.primary,
                                    label: m.revenueM.toStringAsFixed(1),
                                  ),
                                  const SizedBox(width: 4),
                                  _ChartBar(
                                    height: (m.expensesM / 6.0) * 145,
                                    color: AppColors.warning,
                                    label: m.expensesM.toStringAsFixed(1),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                m.month,
                                style: const TextStyle(
                                    fontSize: 12, fontWeight: FontWeight.w700),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _LegendDot(color: AppColors.primary, label: 'Revenue'),
                        SizedBox(width: 20),
                        _LegendDot(
                            color: AppColors.warning, label: 'Expenses'),
                      ],
                    ),
                  ],
                ),
              );

              final attendanceCard = LiquidGlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.trending_up_rounded,
                            color: AppColors.success, size: 20),
                        SizedBox(width: 8),
                        Text(
                          'Monthly Attendance & Fee Health',
                          style: TextStyle(
                              fontSize: 15, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    ...monthlySeries.map((m) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(m.month,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13)),
                                Text(
                                  '${m.attendancePct}% Attendance',
                                  style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.success),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: LinearProgressIndicator(
                                value: m.attendancePct / 100,
                                minHeight: 8,
                                backgroundColor:
                                    AppColors.success.withAlpha(30),
                                valueColor: const AlwaysStoppedAnimation(
                                    AppColors.success),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              );

              if (wide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 3, child: revenueCard),
                    const SizedBox(width: 16),
                    Expanded(flex: 2, child: attendanceCard),
                  ],
                );
              }
              return Column(
                children: [
                  revenueCard,
                  const SizedBox(height: 16),
                  attendanceCard,
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Future<void> _exportExecutivePdf({
    required String schoolName,
    required String session,
    required int studentCount,
    required int staffCount,
    required double totalInvoiced,
    required double totalCollected,
    required double totalExpenses,
    required double recoveryPct,
    required int booksCount,
    required int routesCount,
  }) async {
    final doc = pw.Document();
    final pkr = NumberFormat('#,##0');

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (ctx) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              schoolName.toUpperCase(),
              style:
                  pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 4),
            pw.Text(
              'Executive Institutional Analytics Report • Session $session',
              style: const pw.TextStyle(fontSize: 12),
            ),
            pw.Divider(),
            pw.SizedBox(height: 12),
            pw.Text('Key Performance Indicators',
                style: pw.TextStyle(
                    fontSize: 14, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 8),
            pw.Bullet(text: 'Active Students Profiled: $studentCount'),
            pw.Bullet(text: 'Active Faculty & Staff: $staffCount'),
            pw.Bullet(
                text: 'Total Invoiced Fees: PKR ${pkr.format(totalInvoiced)}'),
            pw.Bullet(
                text: 'Total Collected Fees: PKR ${pkr.format(totalCollected)} (${recoveryPct.toStringAsFixed(1)}%)'),
            pw.Bullet(
                text: 'Operational Expenses: PKR ${pkr.format(totalExpenses)}'),
            pw.Bullet(
                text: 'Net Surplus: PKR ${pkr.format(totalCollected - totalExpenses)}'),
            pw.Bullet(text: 'Library Titles Tracked: $booksCount'),
            pw.Bullet(text: 'Active Transport Routes: $routesCount'),
            pw.SizedBox(height: 24),
            pw.Text(
              'Generated by Swiss Science School Autonomous AI-Powered ERP on ${DateFormat('yyyy-MM-dd HH:mm').format(DateTime.now())}',
              style: const pw.TextStyle(fontSize: 10),
            ),
          ],
        ),
      ),
    );

    await Printing.layoutPdf(onLayout: (_) async => doc.save());
  }
}

class _MonthlyFinanceBar {
  final String month;
  final double revenueM;
  final double expensesM;
  final double attendancePct;

  const _MonthlyFinanceBar(
      this.month, this.revenueM, this.expensesM, this.attendancePct);
}

class _KpiTile extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color color;

  const _KpiTile({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return LiquidGlassCard(
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withAlpha(25),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontSize: 11, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(value,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w800)),
                const SizedBox(height: 2),
                Text(subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11, color: Colors.grey)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ChartBar extends StatelessWidget {
  final double height;
  final Color color;
  final String label;

  const _ChartBar(
      {required this.height, required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(label,
            style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w600)),
        const SizedBox(height: 3),
        Container(
          width: 16,
          height: height,
          decoration: BoxDecoration(
            color: color,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
          ),
        ),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
      ],
    );
  }
}
