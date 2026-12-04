import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/liquid_glass.dart';
import '../../../core/services/pdf_document_service.dart';
import '../domain/fee_challan_model.dart';

class FeeChallanDialog extends StatelessWidget {
  final FeeChallanModel challan;

  const FeeChallanDialog({super.key, required this.challan});

  static void show(BuildContext context, FeeChallanModel challan) {
    showDialog(
      context: context,
      builder: (ctx) => FeeChallanDialog(challan: challan),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 880),
        child: LiquidGlassContainer(
          borderRadius: 24,
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.accountantBadge.withAlpha(25),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.receipt_long_rounded,
                            color: AppColors.accountantBadge, size: 24),
                      ),
                      const SizedBox(width: 14),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Official Fee Challan: ${challan.challanNumber}',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const Text(
                            'Automated 3-Copy Institutional Invoice (Bank / School / Student)',
                            style: TextStyle(fontSize: 11, color: Colors.grey),
                          ),
                        ],
                      ),
                    ],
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

              // 3-Copy Layout (Horizontal scroll on mobile, side-by-side on desktop)
              Flexible(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildChallanCopy('BANK COPY', Colors.indigo, isDark),
                      const SizedBox(width: 14),
                      _buildChallanCopy('INSTITUTION COPY', Colors.teal, isDark),
                      const SizedBox(width: 14),
                      _buildChallanCopy('STUDENT / PARENT COPY', Colors.deepPurple, isDark),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),
              // Footer Print Action
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      LiquidGlassBadge(label: challan.status.displayName, color: challan.status.color),
                      if (challan.receiptNumber != null) ...[
                        const SizedBox(width: 10),
                        Text('Receipt: ${challan.receiptNumber}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                      ],
                    ],
                  ),
                  ElevatedButton.icon(
                    onPressed: () async {
                      await Printing.layoutPdf(
                        name: 'GCMS_Challan_${challan.challanNumber}',
                        onLayout: (format) async =>
                            PdfDocumentService.generateFeeChallanPdf(challan),
                      );
                    },
                    icon: const Icon(Icons.print_rounded, size: 16),
                    label: const Text('Print 3-Copy Challan (PDF)'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChallanCopy(String copyTitle, Color brandColor, bool isDark) {
    return Container(
      width: 260,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B).withAlpha(180) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: brandColor.withAlpha(80), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 4),
            decoration: BoxDecoration(
              color: brandColor.withAlpha(30),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              copyTitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: brandColor,
                letterSpacing: 0.5,
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Govt. Central Model School, Lahore',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
          ),
          const Text(
            'Authorized: HBL Lower Mall Branch',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 9, color: Colors.grey),
          ),
          const Divider(height: 16),

          _buildRow('Challan #', challan.challanNumber),
          _buildRow('Roll No', challan.rollNumber),
          _buildRow('GR #', challan.grNumber),
          _buildRow('Name', challan.studentName),
          _buildRow('Class', '${challan.grade}-${challan.section}'),
          _buildRow('Billing Month', challan.monthYear),
          _buildRow('Due Date', challan.dueDate),
          const Divider(height: 14),

          ...challan.items.map((item) => _buildFeeRow(item.head, item.amount.toInt())),
          const Divider(height: 14),

          _buildFeeRow('Net Payable', challan.subTotal.toInt(), isBold: true),
          _buildFeeRow('Late Surcharge', challan.lateFee.toInt(), isDim: true),
          _buildFeeRow('After Due Date', challan.totalPayableAfterDueDate.toInt(), isBold: true, highlightColor: AppColors.error),
          const SizedBox(height: 16),

          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Cashier Stamp', style: TextStyle(fontSize: 9, color: Colors.grey)),
              Text('Officer Sign', style: TextStyle(fontSize: 9, color: Colors.grey)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRow(String label, String val) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
          Text(val, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildFeeRow(String head, int amt, {bool isBold = false, bool isDim = false, Color? highlightColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              head,
              style: TextStyle(
                fontSize: 10,
                fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
                color: isDim ? Colors.grey : null,
              ),
            ),
          ),
          Text(
            'PKR $amt',
            style: TextStyle(
              fontSize: 10,
              fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
              color: highlightColor,
            ),
          ),
        ],
      ),
    );
  }
}
