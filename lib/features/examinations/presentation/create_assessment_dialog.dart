import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/liquid_glass.dart';

class AssessmentItem {
  final String id;
  final String title;
  final String type;
  final String grade;
  final String section;
  final String subject;
  final int totalMarks;
  final String date;
  final bool isLocked;

  const AssessmentItem({
    required this.id,
    required this.title,
    required this.type,
    required this.grade,
    required this.section,
    required this.subject,
    required this.totalMarks,
    required this.date,
    this.isLocked = false,
  });
}

/// Dialog for teachers to create a new custom assessment (e.g. Quiz 1, Physics Lab Test, Assignment 1).
class CreateAssessmentDialog extends StatefulWidget {
  final String grade;
  final String section;
  final String subject;
  final Function(AssessmentItem) onCreated;

  const CreateAssessmentDialog({
    super.key,
    required this.grade,
    required this.section,
    required this.subject,
    required this.onCreated,
  });

  static void show(
    BuildContext context, {
    required String grade,
    required String section,
    required String subject,
    required Function(AssessmentItem) onCreated,
  }) {
    showDialog(
      context: context,
      builder: (context) => CreateAssessmentDialog(
        grade: grade,
        section: section,
        subject: subject,
        onCreated: onCreated,
      ),
    );
  }

  @override
  State<CreateAssessmentDialog> createState() => _CreateAssessmentDialogState();
}

class _CreateAssessmentDialogState extends State<CreateAssessmentDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController(text: 'Quiz 1');
  final _totalMarksController = TextEditingController(text: '20');
  String _assessmentType = 'Quiz';

  @override
  void dispose() {
    _titleController.dispose();
    _totalMarksController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      final item = AssessmentItem(
        id: 'asm-${DateTime.now().millisecondsSinceEpoch}',
        title: _titleController.text.trim(),
        type: _assessmentType,
        grade: widget.grade,
        section: widget.section,
        subject: widget.subject,
        totalMarks: int.tryParse(_totalMarksController.text.trim()) ?? 20,
        date: DateTime.now().toIso8601String().split('T').first,
      );

      widget.onCreated(item);
      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Assessment "${item.title}" created successfully!'),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: LiquidGlassContainer(
          borderRadius: 24,
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withAlpha(25),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.assignment_rounded,
                          color: AppColors.primary, size: 24),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Create New Assessment',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            '${widget.subject} (${widget.grade}-${widget.section})',
                            style: const TextStyle(fontSize: 11, color: Colors.grey),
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

                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'Assessment Title / Name *',
                    hintText: 'e.g. Quiz 1, Assignment 1, Lab Test 2',
                    prefixIcon: Icon(Icons.edit_outlined, size: 20),
                  ),
                  validator: (val) =>
                      val == null || val.trim().isEmpty ? 'Please enter assessment title' : null,
                ),
                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _assessmentType,
                        decoration: const InputDecoration(
                          labelText: 'Assessment Category',
                        ),
                        items: ['Quiz', 'Assignment', 'Lab Test', 'Class Test', 'Mid-Term Exam']
                            .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                            .toList(),
                        onChanged: (v) => setState(() => _assessmentType = v!),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _totalMarksController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Total Marks *',
                          hintText: 'e.g. 20',
                          prefixIcon: Icon(Icons.onetwothree_rounded, size: 20),
                        ),
                        validator: (val) =>
                            val == null || val.trim().isEmpty ? 'Enter total marks' : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                ElevatedButton.icon(
                  onPressed: _submit,
                  icon: const Icon(Icons.add_circle_rounded, size: 18),
                  label: const Text('Create Assessment'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
