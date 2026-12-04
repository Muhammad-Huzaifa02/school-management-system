import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/liquid_glass.dart';
import '../../../core/services/pdf_document_service.dart';
import '../domain/report_card_model.dart';

class ReportCardDialog extends StatelessWidget {
  final StudentReportCard reportCard;

  const ReportCardDialog({super.key, required this.reportCard});

  static void show(BuildContext context, StudentReportCard reportCard) {
    showDialog(
      context: context,
      builder: (ctx) => ReportCardDialog(reportCard: reportCard),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: LiquidGlassContainer(
          borderRadius: 24,
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Institutional Report Card Header
              Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.primary, AppColors.primaryLight],
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.school_rounded, color: Colors.white, size: 28),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Govt. Central Model School, Lahore',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.2,
                          ),
                        ),
                        Text(
                          'Official Examination Result Gazette • ${reportCard.term}',
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark
                                ? AppColors.darkTextSecondary
                                : AppColors.lightTextSecondary,
                            fontWeight: FontWeight.w500,
                          ),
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
              const SizedBox(height: 18),
              const Divider(),
              const SizedBox(height: 14),

              // Student Particulars Bar
              LiquidGlassContainer(
                borderRadius: 14,
                padding: const EdgeInsets.all(14),
                surfaceColor: AppColors.primaryLight.withAlpha(15),
                borderColor: AppColors.primaryLight.withAlpha(40),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildMetaColumn('Student Name', reportCard.studentName),
                    _buildMetaColumn('Roll Number', reportCard.rollNumber),
                    _buildMetaColumn('GR Number', reportCard.grNumber),
                    _buildMetaColumn('Class & Sec', '${reportCard.grade}-${reportCard.section}'),
                    _buildMetaColumn('Class Standing', reportCard.classPosition, isHighlighted: true),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Subject Marks Table
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Row(
                          children: [
                            Expanded(flex: 3, child: Text('Subject', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                            Expanded(flex: 2, child: Center(child: Text('Max Marks', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)))),
                            Expanded(flex: 2, child: Center(child: Text('Obtained', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)))),
                            Expanded(flex: 2, child: Center(child: Text('Grade', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)))),
                            Expanded(flex: 2, child: Text('Remarks', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),
                      ...reportCard.subjectMarks.map((sm) {
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            border: Border(bottom: BorderSide(color: isDark ? AppColors.darkGlassBorder : AppColors.lightGlassBorder)),
                          ),
                          child: Row(
                            children: [
                              Expanded(flex: 3, child: Text(sm.subjectName, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13))),
                              Expanded(flex: 2, child: Center(child: Text('${sm.totalMarks.toInt()}'))),
                              Expanded(flex: 2, child: Center(child: Text('${sm.obtainedMarks.toInt()}', style: const TextStyle(fontWeight: FontWeight.bold)))),
                              Expanded(
                                flex: 2,
                                child: Center(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: sm.gradeColor.withAlpha(25),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      sm.letterGrade,
                                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: sm.gradeColor),
                                    ),
                                  ),
                                ),
                              ),
                              Expanded(flex: 2, child: Text(sm.remarks ?? '-', style: const TextStyle(fontSize: 11, color: Colors.grey))),
                            ],
                          ),
                        );
                      }),
                      const SizedBox(height: 14),

                      // Grand Total & Overall Result
                      LiquidGlassContainer(
                        borderRadius: 14,
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Total Marks Obtained', style: TextStyle(fontSize: 11, color: Colors.grey)),
                                const SizedBox(height: 2),
                                Text(
                                  '${reportCard.totalObtained.toInt()} / ${reportCard.grandTotal.toInt()} (${reportCard.overallPercentage.toStringAsFixed(1)}%)',
                                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                const Text('Final Grade: ', style: TextStyle(fontWeight: FontWeight.bold)),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: reportCard.overallGradeColor.withAlpha(30),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(color: reportCard.overallGradeColor),
                                  ),
                                  child: Text(
                                    reportCard.overallGrade,
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                      color: reportCard.overallGradeColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Principal / Board Remarks: "${reportCard.generalRemarks}"',
                        style: const TextStyle(fontSize: 12, fontStyle: FontStyle.italic),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),
              // Footer Print & Sign-off Actions
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.verified_rounded, size: 16, color: AppColors.success),
                      SizedBox(width: 6),
                      Text('Signed by Principal Prof. Tariq Mahmood', style: TextStyle(fontSize: 11, color: AppColors.success)),
                    ],
                  ),
                  ElevatedButton.icon(
                    onPressed: () async {
                      await Printing.layoutPdf(
                        name: 'GCMS_ReportCard_${reportCard.rollNumber}',
                        onLayout: (format) async =>
                            PdfDocumentService.generateReportCardPdf(reportCard),
                      );
                    },
                    icon: const Icon(Icons.print_rounded, size: 16),
                    label: const Text('Export Official PDF'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMetaColumn(String title, String val, {bool isHighlighted = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 10, color: Colors.grey)),
        const SizedBox(height: 2),
        Text(
          val,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: isHighlighted ? AppColors.ownerBadge : null,
          ),
        ),
      ],
    );
  }
}
