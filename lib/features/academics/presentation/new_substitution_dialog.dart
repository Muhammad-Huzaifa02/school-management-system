import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/liquid_glass.dart';
import '../domain/timetable_model.dart';
import 'academics_provider.dart';

class NewSubstitutionDialog extends ConsumerStatefulWidget {
  const NewSubstitutionDialog({super.key});

  static void show(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => const NewSubstitutionDialog(),
    );
  }

  @override
  ConsumerState<NewSubstitutionDialog> createState() =>
      _NewSubstitutionDialogState();
}

class _NewSubstitutionDialogState extends ConsumerState<NewSubstitutionDialog> {
  final _formKey = GlobalKey<FormState>();
  final _originalTeacherController = TextEditingController();
  final _substituteTeacherController = TextEditingController();
  final _reasonController = TextEditingController(text: 'On approved official leave');
  String _period = 'Period 2 (08:45 AM - 09:30 AM)';
  String _grade = 'Grade 10';
  String _section = 'A';
  String _subject = 'Mathematics';

  @override
  void dispose() {
    _originalTeacherController.dispose();
    _substituteTeacherController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      final sub = TeacherSubstitution(
        id: 'sub-${DateTime.now().millisecondsSinceEpoch}',
        originalTeacher: _originalTeacherController.text.trim(),
        substituteTeacher: _substituteTeacherController.text.trim(),
        date: DateTime.now().toIso8601String().split('T').first,
        period: _period,
        grade: _grade,
        section: _section,
        subject: _subject,
        reason: _reasonController.text.trim(),
      );

      ref.read(academicsProvider.notifier).addTeacherSubstitution(sub);
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Substitution allocated and timetable adjusted.'),
          backgroundColor: AppColors.secondary,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 580),
        child: LiquidGlassContainer(
          borderRadius: 24,
          padding: const EdgeInsets.all(28),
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
                        color: AppColors.secondary.withAlpha(25),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.swap_horiz_rounded,
                          color: AppColors.secondary, size: 24),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Assign Teacher Substitution',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            'Vice Principal Supervision & Daily Scheduling',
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
                const SizedBox(height: 18),
                const Divider(),
                const SizedBox(height: 14),

                TextFormField(
                  controller: _originalTeacherController,
                  decoration: const InputDecoration(
                    labelText: 'Original Teacher (On Leave) *',
                    hintText: 'e.g. Prof. Tariq Mahmood',
                    prefixIcon: Icon(Icons.person_off_rounded, size: 20),
                  ),
                  validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 14),

                TextFormField(
                  controller: _substituteTeacherController,
                  decoration: const InputDecoration(
                    labelText: 'Substitute Teacher (Assigned) *',
                    hintText: 'e.g. Muhammad Naveed',
                    prefixIcon: Icon(Icons.person_outline_rounded, size: 20),
                  ),
                  validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 14),

                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: DropdownButtonFormField<String>(
                        initialValue: _period,
                        decoration: const InputDecoration(labelText: 'Period'),
                        items: [
                          'Period 1 (08:00 AM - 08:45 AM)',
                          'Period 2 (08:45 AM - 09:30 AM)',
                          'Period 3 (09:30 AM - 10:15 AM)',
                          'Period 4 (10:15 AM - 11:00 AM)',
                          'Period 5 (11:30 AM - 12:15 PM)',
                          'Period 6 (12:15 PM - 01:00 PM)',
                          'Period 7 (01:00 PM - 01:45 PM)',
                        ].map((p) => DropdownMenuItem(value: p, child: Text(p, style: const TextStyle(fontSize: 12)))).toList(),
                        onChanged: (v) => setState(() => _period = v!),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _grade,
                        decoration: const InputDecoration(labelText: 'Class'),
                        items: ['Grade 10', 'Grade 9', 'Grade 8']
                            .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                            .toList(),
                        onChanged: (v) => setState(() => _grade = v!),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _section,
                        decoration: const InputDecoration(labelText: 'Section'),
                        items: ['A', 'B', 'C']
                            .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                            .toList(),
                        onChanged: (v) => setState(() => _section = v!),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                DropdownButtonFormField<String>(
                  initialValue: _subject,
                  decoration: const InputDecoration(labelText: 'Subject'),
                  items: ['Mathematics', 'Physics', 'Chemistry', 'Biology', 'English', 'Urdu']
                      .map((sub) => DropdownMenuItem(value: sub, child: Text(sub)))
                      .toList(),
                  onChanged: (v) => setState(() => _subject = v!),
                ),
                const SizedBox(height: 14),

                TextFormField(
                  controller: _reasonController,
                  decoration: const InputDecoration(
                    labelText: 'Reason for Substitution',
                    prefixIcon: Icon(Icons.info_outline_rounded, size: 20),
                  ),
                ),
                const SizedBox(height: 24),

                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton.icon(
                      onPressed: _submit,
                      icon: const Icon(Icons.check_rounded, size: 16),
                      label: const Text('Confirm Substitution'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.secondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
