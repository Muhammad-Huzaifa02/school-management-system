import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/liquid_glass.dart';
import '../domain/student_model.dart';
import '../domain/student_status.dart';
import 'students_provider.dart';

class NewAdmissionDialog extends ConsumerStatefulWidget {
  const NewAdmissionDialog({super.key});

  static void show(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => const NewAdmissionDialog(),
    );
  }

  @override
  ConsumerState<NewAdmissionDialog> createState() => _NewAdmissionDialogState();
}

class _NewAdmissionDialogState extends ConsumerState<NewAdmissionDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _dobController = TextEditingController(text: '2012-04-10');
  final _bFormController = TextEditingController(text: '35202-');
  final _guardianNameController = TextEditingController();
  final _guardianCnicController = TextEditingController(text: '35202-');
  final _guardianPhoneController = TextEditingController(text: '+92 300 ');
  final _addressController = TextEditingController(text: 'Lahore, Pakistan');

  String _gender = 'Male';
  String _grade = 'Class 9th (Boys)';
  String _bloodGroup = 'B+';

  static const List<String> kSwissSchoolClasses = [
    'PG (Playgroup)',
    'Nursery',
    'KG (Kindergarten)',
    'Prep',
    'Class 1',
    'Class 2',
    'Class 3',
    'Class 4',
    'Class 5',
    'Class 6',
    'Class 7',
    'Pre 9th (Boys)',
    'Pre 9th (Girls)',
    'Class 9th (Boys)',
    'Class 9th (Girls)',
    'Class 10th (Boys)',
    'Class 10th (Girls)',
    'Class 11th (1st Year - Boys)',
    'Class 11th (1st Year - Girls)',
    'Class 12th (2nd Year - Boys)',
    'Class 12th (2nd Year - Girls)',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _dobController.dispose();
    _bFormController.dispose();
    _guardianNameController.dispose();
    _guardianCnicController.dispose();
    _guardianPhoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      final appNum = 'ADM-2026-${(100 + ref.read(studentsProvider).applications.length + 1)}';

      final newApp = AdmissionApplicationModel(
        id: 'app-${DateTime.now().millisecondsSinceEpoch}',
        applicationNumber: appNum,
        applicantName: _nameController.text.trim(),
        gender: _gender,
        dateOfBirth: _dobController.text.trim(),
        appliedGrade: _grade,
        guardianName: _guardianNameController.text.trim(),
        guardianPhone: _guardianPhoneController.text.trim(),
        guardianCnic: _guardianCnicController.text.trim(),
        submissionDate: DateTime.now().toIso8601String().split('T').first,
        stage: AdmissionStage.underReview,
        reviewerNotes: 'New application registered via Admissions Desk.',
      );

      ref.read(studentsProvider.notifier).submitNewApplication(newApp);

      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Admission Application #$appNum submitted successfully!'),
          backgroundColor: AppColors.success,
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
        constraints: const BoxConstraints(maxWidth: 620),
        child: LiquidGlassContainer(
          borderRadius: 24,
          padding: const EdgeInsets.all(28),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.admissionsBadge.withAlpha(25),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.person_add_alt_1_rounded,
                          color: AppColors.admissionsBadge,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 14),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Register New Admission Application',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              'Swiss Science School (Admissions Desk)',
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
                  const SizedBox(height: 16),

                  // Student Details
                  const Text('Student Particulars',
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryLight)),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Applicant Full Name *',
                      prefixIcon: Icon(Icons.person_outline_rounded, size: 20),
                    ),
                    validator: (val) =>
                        val == null || val.isEmpty ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),

                  Row(
                    children: [
                      SizedBox(
                        width: 120,
                        child: DropdownButtonFormField<String>(
                          initialValue: _gender,
                          decoration: const InputDecoration(labelText: 'Gender'),
                          items: const [
                            DropdownMenuItem(value: 'Male', child: Text('Male')),
                            DropdownMenuItem(value: 'Female', child: Text('Female')),
                          ],
                          onChanged: (v) => setState(() => _gender = v!),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _grade,
                          decoration: const InputDecoration(labelText: 'Grade / Class Applying For'),
                          items: kSwissSchoolClasses
                              .map(
                                (c) => DropdownMenuItem(
                                  value: c,
                                  child: Text(c, overflow: TextOverflow.ellipsis),
                                ),
                              )
                              .toList(),
                          onChanged: (v) => setState(() => _grade = v!),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _dobController,
                          decoration: const InputDecoration(
                            labelText: 'Date of Birth (YYYY-MM-DD)',
                            prefixIcon: Icon(Icons.calendar_today_outlined, size: 18),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _bloodGroup,
                          decoration: const InputDecoration(labelText: 'Blood Group'),
                          items: ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-']
                              .map((bg) => DropdownMenuItem(value: bg, child: Text(bg)))
                              .toList(),
                          onChanged: (v) => setState(() => _bloodGroup = v!),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _bFormController,
                    decoration: const InputDecoration(
                      labelText: 'Nadra B-Form / Registration # *',
                      prefixIcon: Icon(Icons.credit_card_rounded, size: 20),
                    ),
                    validator: (val) =>
                        val == null || val.isEmpty ? 'Required' : null,
                  ),
                  const SizedBox(height: 20),

                  // Guardian Details
                  const Text('Parent / Guardian Particulars',
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryLight)),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _guardianNameController,
                    decoration: const InputDecoration(
                      labelText: 'Father / Guardian Name *',
                      prefixIcon: Icon(Icons.family_restroom_rounded, size: 20),
                    ),
                    validator: (val) =>
                        val == null || val.isEmpty ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _guardianCnicController,
                          decoration: const InputDecoration(
                            labelText: 'Guardian CNIC *',
                            prefixIcon: Icon(Icons.badge_outlined, size: 20),
                          ),
                          validator: (val) =>
                              val == null || val.isEmpty ? 'Required' : null,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _guardianPhoneController,
                          decoration: const InputDecoration(
                            labelText: 'Phone Number *',
                            prefixIcon: Icon(Icons.phone_outlined, size: 20),
                          ),
                          validator: (val) =>
                              val == null || val.isEmpty ? 'Required' : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _addressController,
                    decoration: const InputDecoration(
                      labelText: 'Residential Address',
                      prefixIcon: Icon(Icons.home_outlined, size: 20),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Submit Actions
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
                        icon: const Icon(Icons.save_rounded, size: 18),
                        label: const Text('Register Application'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
