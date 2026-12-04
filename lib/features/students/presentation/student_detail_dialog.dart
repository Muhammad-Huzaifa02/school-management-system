import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/liquid_glass.dart';
import '../../../core/services/pdf_document_service.dart';
import '../domain/student_model.dart';
import '../domain/student_status.dart';

class StudentDetailDialog extends StatelessWidget {
  final StudentModel student;

  const StudentDetailDialog({super.key, required this.student});

  static void show(BuildContext context, StudentModel student) {
    showDialog(
      context: context,
      builder: (ctx) => StudentDetailDialog(student: student),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680),
        child: LiquidGlassContainer(
          borderRadius: 24,
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with Student Avatar, Name, GR & Status
              Row(
                children: [
                  CircleAvatar(
                    radius: 32,
                    backgroundColor: AppColors.primaryLight.withAlpha(40),
                    child: Text(
                      student.fullName.substring(0, 1),
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryLight,
                      ),
                    ),
                  ),
                  const SizedBox(width: 18),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              student.fullName,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(width: 10),
                            LiquidGlassBadge(
                              label: student.status.displayName,
                              color: student.status.color,
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${student.grade} - Section ${student.section}  |  Roll No: ${student.rollNumber}',
                          style: TextStyle(
                            fontSize: 13,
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
              const SizedBox(height: 20),
              const Divider(),
              const SizedBox(height: 16),

              // Detail Sections Grid
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSectionTitle('Academic & Registration Information'),
                      const SizedBox(height: 10),
                      _buildInfoGrid([
                        _InfoItem('General Register (GR) #', student.grNumber),
                        _InfoItem('Roll Number', student.rollNumber),
                        _InfoItem('Class & Section', '${student.grade} (${student.section})'),
                        _InfoItem('Academic Session', student.academicSession),
                        _InfoItem('Admission Date', student.admissionDate),
                        _InfoItem('B-Form / CNIC #', student.bFormNumber),
                        _InfoItem('Date of Birth', student.dateOfBirth),
                        _InfoItem('Blood Group', student.bloodGroup),
                      ]),
                      const SizedBox(height: 20),

                      _buildSectionTitle('Guardian & Contact Information'),
                      const SizedBox(height: 10),
                      _buildInfoGrid([
                        _InfoItem('Guardian Name', student.guardianName),
                        _InfoItem('Relationship', student.guardianRelation),
                        _InfoItem('Guardian CNIC', student.guardianCnic),
                        _InfoItem('Primary Phone', student.guardianPhone),
                        _InfoItem('Emergency Contact', student.emergencyContact),
                        _InfoItem('Residential Address', student.residentialAddress),
                      ]),
                      const SizedBox(height: 20),

                      _buildSectionTitle('Performance & Fee Status'),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: LiquidGlassContainer(
                              borderRadius: 12,
                              padding: const EdgeInsets.all(12),
                              surfaceColor: AppColors.success.withAlpha(15),
                              borderColor: AppColors.success.withAlpha(40),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Attendance Rate',
                                      style: TextStyle(fontSize: 11, color: Colors.grey)),
                                  const SizedBox(height: 4),
                                  Text('${student.attendanceRate}%',
                                      style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.success)),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: LiquidGlassContainer(
                              borderRadius: 12,
                              padding: const EdgeInsets.all(12),
                              surfaceColor: AppColors.info.withAlpha(15),
                              borderColor: AppColors.info.withAlpha(40),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Fee Challan Status',
                                      style: TextStyle(fontSize: 11, color: Colors.grey)),
                                  const SizedBox(height: 4),
                                  Text(student.feeStatus,
                                      style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.info)),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      _buildSectionTitle('Prerequisite Document Checklist (SRS)'),
                      const SizedBox(height: 10),
                      _buildChecklistTile('Nadra B-Form / Birth Certificate', student.hasBFormSubmitted),
                      _buildChecklistTile('Father / Guardian CNIC Copy', student.hasFatherCnicSubmitted),
                      _buildChecklistTile('Previous School Leaving Certificate', student.hasLeavingCertificateSubmitted),
                      _buildChecklistTile('Passport-sized Color Photographs (x4)', true),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),
              // Footer Actions
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton.icon(
                    onPressed: () async {
                      await Printing.layoutPdf(
                        name: 'GCMS_StudentCard_${student.rollNumber}',
                        onLayout: (format) async =>
                            PdfDocumentService.generateStudentIDCardPdf(student),
                      );
                    },
                    icon: const Icon(Icons.print_outlined, size: 16),
                    label: const Text('Print Student Card'),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Close Record'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.3,
        color: AppColors.primaryLight,
      ),
    );
  }

  Widget _buildInfoGrid(List<_InfoItem> items) {
    return LayoutBuilder(builder: (context, constraints) {
      final isWide = constraints.maxWidth > 400;
      return Wrap(
        spacing: 16,
        runSpacing: 10,
        children: items.map((item) {
          return SizedBox(
            width: isWide ? (constraints.maxWidth - 20) / 2 : constraints.maxWidth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.label,
                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                ),
                const SizedBox(height: 2),
                Text(
                  item.value,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      );
    });
  }

  Widget _buildChecklistTile(String label, bool isChecked) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(
            isChecked ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
            color: isChecked ? AppColors.success : Colors.grey,
            size: 18,
          ),
          const SizedBox(width: 10),
          Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}

class _InfoItem {
  final String label;
  final String value;
  const _InfoItem(this.label, this.value);
}
