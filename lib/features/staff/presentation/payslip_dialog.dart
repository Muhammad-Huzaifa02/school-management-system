import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/liquid_glass.dart';
import '../../../core/services/pdf_document_service.dart';
import '../domain/payroll_model.dart';

class PayslipDialog extends StatelessWidget {
  final PayrollRecord payroll;

  const PayslipDialog({super.key, required this.payroll});

  static void show(BuildContext context, PayrollRecord payroll) {
    showDialog(
      context: context,
      builder: (ctx) => PayslipDialog(payroll: payroll),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 620),
        child: LiquidGlassContainer(
          borderRadius: 24,
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.secondary.withAlpha(25),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.badge_rounded, color: AppColors.secondary, size: 24),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Govt. Central Model School, Lahore',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          'Official Monthly Salary & Disbursal Slip',
                          style: TextStyle(fontSize: 11, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 14),

              // Staff Meta Box
              LiquidGlassContainer(
                borderRadius: 14,
                padding: const EdgeInsets.all(16),
                surfaceColor: AppColors.primaryLight.withAlpha(15),
                borderColor: AppColors.primaryLight.withAlpha(40),
                child: Column(
                  children: [
                    _buildMetaRow('Faculty / Staff Member', payroll.staffName, isBold: true),
                    _buildMetaRow('Staff ID', payroll.staffId),
                    _buildMetaRow('Designation', payroll.designation),
                    _buildMetaRow('Department', payroll.department),
                    _buildMetaRow('Billing Month', payroll.monthYear),
                    if (payroll.paymentReference != null)
                      _buildMetaRow('Disbursal Reference', payroll.paymentReference!),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Salary Breakdown
              _buildSalaryRow('Basic Monthly Pay', payroll.basicSalary.toInt()),
              _buildSalaryRow('Allowances & Benefits (+)', payroll.allowances.toInt(), color: AppColors.success),
              _buildSalaryRow('Tax & Deductions (-)', payroll.deductions.toInt(), color: AppColors.error),
              const Divider(height: 20),

              // Net Disbursal
              LiquidGlassContainer(
                borderRadius: 12,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Net Salary Disbursed', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    Text(
                      'PKR ${payroll.netDisbursed.toInt()}',
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: AppColors.success),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Signatures & Approvals
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Prepared by: Bursar', style: TextStyle(fontSize: 11, color: Colors.grey)),
                  const Text('Verified: Principal', style: TextStyle(fontSize: 11, color: Colors.grey)),
                  Text(
                    payroll.isApprovedByOwner ? 'Authorized: Owner' : 'Pending Owner Sign',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: payroll.isApprovedByOwner ? AppColors.ownerBadge : AppColors.warning,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Actions
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  ElevatedButton.icon(
                    onPressed: () async {
                      await Printing.layoutPdf(
                        name: 'GCMS_PaySlip_${payroll.staffId}',
                        onLayout: (format) async =>
                            PdfDocumentService.generatePayslipPdf(payroll),
                      );
                    },
                    icon: const Icon(Icons.print_rounded, size: 16),
                    label: const Text('Export Official Pay Slip (PDF)'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMetaRow(String label, String val, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
          Text(val, style: TextStyle(fontSize: 12, fontWeight: isBold ? FontWeight.bold : FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildSalaryRow(String head, int amt, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(head, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
          Text('PKR $amt', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }
}
