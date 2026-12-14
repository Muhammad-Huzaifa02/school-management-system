import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/responsive/responsive_layout.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/liquid_glass.dart';
import 'assessment_marks_entry_screen.dart';
import 'create_assessment_dialog.dart';

/// Screen 4: Class Assessments & Grades List Screen.
/// Opened when teacher selects "Grades & Assessments" from ClassHubScreen.
/// Shows "+ Create New Assessment" button, and list of created assessments (Quiz 1, Assignment 1, etc.).
/// Tapping an assessment opens AssessmentMarksEntryScreen.
class ClassGradesScreen extends ConsumerStatefulWidget {
  final String grade;
  final String section;
  final String subject;

  const ClassGradesScreen({
    super.key,
    required this.grade,
    required this.section,
    required this.subject,
  });

  static void navigateTo(
    BuildContext context, {
    required String grade,
    required String section,
    required String subject,
  }) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ClassGradesScreen(
          grade: grade,
          section: section,
          subject: subject,
        ),
      ),
    );
  }

  @override
  ConsumerState<ClassGradesScreen> createState() => _ClassGradesScreenState();
}

class _ClassGradesScreenState extends ConsumerState<ClassGradesScreen> {
  final List<AssessmentItem> _assessments = [];

  @override
  void initState() {
    super.initState();
    // Default initial assessments
    _assessments.addAll([
      AssessmentItem(
        id: 'asm-001',
        title: 'Quiz 1 (Chapter 1 & 2)',
        type: 'Quiz',
        grade: widget.grade,
        section: widget.section,
        subject: widget.subject,
        totalMarks: 20,
        date: '2026-11-20',
      ),
      AssessmentItem(
        id: 'asm-002',
        title: 'Assignment 1 — Numerical Problems',
        type: 'Assignment',
        grade: widget.grade,
        section: widget.section,
        subject: widget.subject,
        totalMarks: 25,
        date: '2026-11-15',
      ),
    ]);
  }

  void _addNewAssessment(AssessmentItem item) {
    setState(() {
      _assessments.insert(0, item);
    });
  }

  void _toggleLock(int index) {
    setState(() {
      final current = _assessments[index];
      _assessments[index] = AssessmentItem(
        id: current.id,
        title: current.title,
        type: current.type,
        grade: current.grade,
        section: current.section,
        subject: current.subject,
        totalMarks: current.totalMarks,
        date: current.date,
        isLocked: !current.isLocked,
      );
    });

    final isNowLocked = _assessments[index].isLocked;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(isNowLocked
            ? 'Assessment "${_assessments[index].title}" has been LOCKED!'
            : 'Assessment "${_assessments[index].title}" is now UNLOCKED for edits.'),
        backgroundColor: isNowLocked ? AppColors.error : AppColors.success,
      ),
    );
  }

  void _shareAssessmentSheet(AssessmentItem item) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Sharing assessment sheet for "${item.title}" (${item.grade}-${item.section})...'),
        backgroundColor: AppColors.primary,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveLayout.isMobile(context);

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text('${widget.subject} Assessments (${widget.grade}-${widget.section})'),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(isMobile ? 12 : 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Banner Header with "+ Create New Assessment" Button
            LiquidGlassContainer(
              borderRadius: 20,
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withAlpha(25),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.assessment_rounded,
                        color: AppColors.primary, size: 26),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${widget.subject} (${widget.grade}-$widget.section)',
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          '${_assessments.length} Created Assessments • Term Gradebook',
                          style: const TextStyle(
                              fontSize: 11.5, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () {
                      CreateAssessmentDialog.show(
                        context,
                        grade: widget.grade,
                        section: widget.section,
                        subject: widget.subject,
                        onCreated: _addNewAssessment,
                      );
                    },
                    icon: const Icon(Icons.add_circle_outline_rounded, size: 16),
                    label: const Text('Create New Assessment'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            const Text(
              'Created Class Assessments & Tests',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.2,
              ),
            ),
            const SizedBox(height: 12),

            // Assessment Cards List
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _assessments.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final asm = _assessments[index];

                return LiquidGlassCard(
                  borderRadius: 16,
                  padding: const EdgeInsets.all(16),
                  accentColor: AppColors.primaryLight,
                  onTap: () => AssessmentMarksEntryScreen.navigateTo(
                    context,
                    assessment: asm,
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight.withAlpha(25),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.assignment_turned_in_rounded,
                            color: AppColors.primaryLight, size: 24),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  asm.title,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AppColors.primary.withAlpha(20),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    asm.type,
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'Total Marks: ${asm.totalMarks} • Date: ${asm.date}',
                              style: const TextStyle(
                                  fontSize: 11.5, color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                      // Lock Option (Orange Highlight)
                      IconButton(
                        icon: Icon(
                          asm.isLocked ? Icons.lock_rounded : Icons.lock_open_rounded,
                          size: 18,
                          color: asm.isLocked ? AppColors.error : AppColors.warning,
                        ),
                        tooltip: asm.isLocked ? 'Assessment Locked' : 'Lock Assessment',
                        onPressed: () => _toggleLock(index),
                      ),
                      // Share Option (Red Highlight)
                      IconButton(
                        icon: const Icon(Icons.share_rounded, size: 18, color: AppColors.primaryLight),
                        tooltip: 'Share Assessment Sheet',
                        onPressed: () => _shareAssessmentSheet(asm),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.arrow_forward_ios_rounded,
                          size: 14, color: AppColors.primaryLight),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
