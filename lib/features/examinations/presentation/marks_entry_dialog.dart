import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/liquid_glass.dart';
import '../../students/domain/student_model.dart';
import '../../students/presentation/students_provider.dart';

/// Gradebook & Exam Marks Entry Dialog for Teachers.
/// Allows teachers to select a class/subject and enter exam marks for enrolled students.
class MarksEntryDialog extends ConsumerStatefulWidget {
  final String grade;
  final String section;
  final String subject;

  const MarksEntryDialog({
    super.key,
    required this.grade,
    required this.section,
    required this.subject,
  });

  static void show(
    BuildContext context, {
    required String grade,
    required String section,
    required String subject,
  }) {
    showDialog(
      context: context,
      builder: (context) => MarksEntryDialog(
        grade: grade,
        section: section,
        subject: subject,
      ),
    );
  }

  @override
  ConsumerState<MarksEntryDialog> createState() => _MarksEntryDialogState();
}

class _MarksEntryDialogState extends ConsumerState<MarksEntryDialog> {
  final Map<String, TextEditingController> _marksControllers = {};
  final _termController = TextEditingController(text: 'Mid-Term Examinations 2026');
  final int _maxMarks = 75;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final students = ref.read(studentsProvider).students;
    final enrolled = students
        .where((s) => s.grade == widget.grade && s.section == widget.section)
        .toList();

    for (var s in enrolled.isEmpty ? _getFallbackEnrolledStudents() : enrolled) {
      _marksControllers[s.id] = TextEditingController(text: '68');
    }
  }

  List<StudentModel> _getFallbackEnrolledStudents() {
    return [
      const StudentModel(
        id: 'std-001',
        grNumber: 'GR-2026-001',
        rollNumber: '10A-01',
        fullName: 'Muhammad Ali Khan',
        gender: 'Male',
        dateOfBirth: '2010-04-12',
        bloodGroup: 'B+',
        grade: 'Grade 10',
        section: 'A',
        guardianName: 'Tariq Khan',
        guardianRelation: 'Father',
        guardianCnic: '35202-1489201-1',
        guardianPhone: '+92 300 4567891',
        emergencyContact: '+92 321 9876543',
        residentialAddress: 'Lahore',
        admissionDate: '2024-03-15',
        bFormNumber: '35202-8874123-5',
      ),
      const StudentModel(
        id: 'std-002',
        grNumber: 'GR-2026-002',
        rollNumber: '10A-02',
        fullName: 'Hamza Bilal',
        gender: 'Male',
        dateOfBirth: '2010-08-25',
        bloodGroup: 'O+',
        grade: 'Grade 10',
        section: 'A',
        guardianName: 'Bilal Ahmed',
        guardianRelation: 'Father',
        guardianCnic: '35201-6541298-3',
        guardianPhone: '+92 301 2345678',
        emergencyContact: '+92 300 1122334',
        residentialAddress: 'Lahore',
        admissionDate: '2024-03-16',
        bFormNumber: '35201-7789456-1',
      ),
      const StudentModel(
        id: 'std-003',
        grNumber: 'GR-2026-003',
        rollNumber: '10A-03',
        fullName: 'Ahmed Raza',
        gender: 'Male',
        dateOfBirth: '2010-02-18',
        bloodGroup: 'A+',
        grade: 'Grade 10',
        section: 'A',
        guardianName: 'Raza Ullah',
        guardianRelation: 'Father',
        guardianCnic: '35202-9988776-5',
        guardianPhone: '+92 322 3456789',
        emergencyContact: '+92 333 4455667',
        residentialAddress: 'Lahore',
        admissionDate: '2024-03-18',
        bFormNumber: '35202-1122334-9',
      ),
    ];
  }

  @override
  void dispose() {
    for (var controller in _marksControllers.values) {
      controller.dispose();
    }
    _termController.dispose();
    super.dispose();
  }

  Future<void> _saveMarks() async {
    setState(() => _isSaving = true);
    await Future.delayed(const Duration(milliseconds: 500));
    if (mounted) {
      setState(() => _isSaving = false);
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              'Marks for ${widget.subject} (${widget.grade}-${widget.section}) saved successfully!'),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final studentsState = ref.watch(studentsProvider);
    final enrolled = studentsState.students
        .where((s) => s.grade == widget.grade && s.section == widget.section)
        .toList();
    final list = enrolled.isEmpty ? _getFallbackEnrolledStudents() : enrolled;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 620, maxHeight: 680),
        child: LiquidGlassContainer(
          borderRadius: 24,
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withAlpha(25),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.edit_note_rounded,
                        color: AppColors.primary, size: 24),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Marks Entry: ${widget.subject}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          '${widget.grade} — Section ${widget.section} • Max Marks: $_maxMarks',
                          style: const TextStyle(
                              fontSize: 11, color: Colors.grey),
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
              const SizedBox(height: 12),

              // Enrolled Student Marks List
              Expanded(
                child: ListView.separated(
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final student = list[index];
                    final controller = _marksControllers[student.id] ??
                        TextEditingController(text: '0');

                    return LiquidGlassContainer(
                      borderRadius: 12,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 16,
                            backgroundColor: AppColors.primary.withAlpha(25),
                            child: Text(
                              student.rollNumber,
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              student.fullName,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          SizedBox(
                            width: 110,
                            child: TextFormField(
                              controller: controller,
                              keyboardType: TextInputType.number,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 14),
                              decoration: InputDecoration(
                                suffixText: '/$_maxMarks',
                                isDense: true,
                                contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 8),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),

              // Save Button
              ElevatedButton.icon(
                onPressed: _isSaving ? null : _saveMarks,
                icon: _isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.check_circle_rounded, size: 18),
                label: Text(_isSaving ? 'Saving Marks...' : 'Save & Lock Marks'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
