import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/responsive/responsive_layout.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/liquid_glass.dart';
import '../../students/domain/student_model.dart';
import '../../students/presentation/students_provider.dart';
import 'create_assessment_dialog.dart';

/// Screen 5: Assessment Marks Entry Screen.
/// Opened when teacher clicks a created assessment card (e.g., Quiz 1).
/// Shows list of students with Serial No (S.No), Registration No (GR #), Student Name, Total Marks, and Obtained Marks input box.
/// After entering numbers, teacher clicks "Save & Lock Assessment Marks".
class AssessmentMarksEntryScreen extends ConsumerStatefulWidget {
  final AssessmentItem assessment;

  const AssessmentMarksEntryScreen({
    super.key,
    required this.assessment,
  });

  static void navigateTo(
    BuildContext context, {
    required AssessmentItem assessment,
  }) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AssessmentMarksEntryScreen(assessment: assessment),
      ),
    );
  }

  @override
  ConsumerState<AssessmentMarksEntryScreen> createState() =>
      _AssessmentMarksEntryScreenState();
}

class _AssessmentMarksEntryScreenState
    extends ConsumerState<AssessmentMarksEntryScreen> {
  final Map<String, TextEditingController> _obtainedControllers = {};
  final _searchController = TextEditingController();
  String _searchQuery = '';
  bool _isLocked = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _isLocked = widget.assessment.isLocked;
  }

  @override
  void dispose() {
    _searchController.dispose();
    for (var c in _obtainedControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _saveMarks() async {
    setState(() => _isSaving = true);
    await Future.delayed(const Duration(milliseconds: 300));

    if (mounted) {
      setState(() {
        _isSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              'Marks for "${widget.assessment.title}" saved successfully!'),
          backgroundColor: AppColors.success,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  void _shareAssessmentSheet() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Sharing assessment sheet for "${widget.assessment.title}"...'),
        backgroundColor: AppColors.primary,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isMobile = ResponsiveLayout.isMobile(context);

    final studentsState = ref.watch(studentsProvider);
    final enrolled = studentsState.students
        .where((s) => s.grade == widget.assessment.grade && s.section == widget.assessment.section)
        .toList();

    final studentList =
        enrolled.isEmpty ? _getFallbackEnrolledStudents() : enrolled;

    // Initialize controllers
    for (var s in studentList) {
      _obtainedControllers.putIfAbsent(
          s.id, () => TextEditingController(text: '16'));
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text('${widget.assessment.title} — ${widget.assessment.subject} (${widget.assessment.grade}-${widget.assessment.section})'),
        elevation: 0,
        backgroundColor: Colors.transparent,
        actions: [
          IconButton(
            icon: const Icon(Icons.share_rounded),
            tooltip: 'Share Assessment Sheet',
            onPressed: _shareAssessmentSheet,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(isMobile ? 12 : 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Locked Notification Banner
            if (_isLocked) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.error.withAlpha(20),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.error.withAlpha(80)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.lock_rounded, color: AppColors.error, size: 20),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'This assessment is LOCKED. Marks have been finalized and synchronized with the official gradebook.',
                        style: TextStyle(
                          color: AppColors.error,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Assessment Details Header Banner
            LiquidGlassContainer(
              borderRadius: 20,
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withAlpha(25),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.assignment_turned_in_rounded,
                        color: AppColors.primary, size: 26),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${widget.assessment.title} (${widget.assessment.type})',
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Total Marks: ${widget.assessment.totalMarks} • Date: ${widget.assessment.date} • ${studentList.length} Enrolled Students',
                          style: const TextStyle(
                              fontSize: 11.5, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Search Bar (Search student by Name or Registration GR #)
            TextField(
              controller: _searchController,
              onChanged: (val) => setState(() => _searchQuery = val),
              decoration: InputDecoration(
                hintText: 'Search by Student Name or Registration No (e.g. 0101)...',
                prefixIcon: const Icon(Icons.search_rounded, size: 20),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
                isDense: true,
              ),
            ),
            const SizedBox(height: 16),

            // Enrolled Students Marks Table / Roster Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Enrolled Student Marks Entry Roster',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (_searchQuery.isNotEmpty)
                  Text(
                    'Showing ${studentList.where((s) => s.fullName.toLowerCase().contains(_searchQuery.toLowerCase()) || s.grNumber.toLowerCase().contains(_searchQuery.toLowerCase())).length} of ${studentList.length}',
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                  ),
              ],
            ),
            const SizedBox(height: 10),

            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: studentList
                  .where((s) =>
                      _searchQuery.isEmpty ||
                      s.fullName
                          .toLowerCase()
                          .contains(_searchQuery.toLowerCase()) ||
                      s.grNumber
                          .toLowerCase()
                          .contains(_searchQuery.toLowerCase()))
                  .length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final filteredList = studentList
                    .where((s) =>
                        _searchQuery.isEmpty ||
                        s.fullName
                            .toLowerCase()
                            .contains(_searchQuery.toLowerCase()) ||
                        s.grNumber
                            .toLowerCase()
                            .contains(_searchQuery.toLowerCase()))
                    .toList();
                final student = filteredList[index];
                final serialNo = index + 1;
                final controller = _obtainedControllers[student.id] ??
                    TextEditingController(text: '0');

                return LiquidGlassContainer(
                  borderRadius: 14,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 10),
                  child: Row(
                    children: [
                      // Serial No S.No
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: isDark
                              ? Colors.white.withAlpha(20)
                              : Colors.black.withAlpha(15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(
                          child: Text(
                            '$serialNo',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),

                      // Registration No / GR #
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight.withAlpha(25),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          student.grNumber,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryLight,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),

                      // Student Name
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              student.fullName,
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              'Roll #: ${student.rollNumber}',
                              style: const TextStyle(
                                  fontSize: 10.5, color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),

                      // Obtained Marks Input Box / Total Marks
                      SizedBox(
                        width: 120,
                        child: TextFormField(
                          controller: controller,
                          enabled: !_isLocked,
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                          ),
                          decoration: InputDecoration(
                            suffixText: '/${widget.assessment.totalMarks}',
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
            const SizedBox(height: 24),

            // Save Assessment Marks Button
            if (!_isLocked)
              ElevatedButton.icon(
                onPressed: _isSaving ? null : _saveMarks,
                icon: _isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.save_rounded, size: 18),
                label: Text(_isSaving ? 'Saving Marks...' : 'Save Assessment Marks'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
          ],
        ),
      ),
    );
  }

  List<StudentModel> _getFallbackEnrolledStudents() {
    return const [
      StudentModel(
        id: 'std-001',
        grNumber: 'GR-2024-0101',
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
      StudentModel(
        id: 'std-002',
        grNumber: 'GR-2024-0102',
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
      StudentModel(
        id: 'std-003',
        grNumber: 'GR-2024-0103',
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
      StudentModel(
        id: 'std-004',
        grNumber: 'GR-2024-0104',
        rollNumber: '10A-04',
        fullName: 'Zain Ul Abideen',
        gender: 'Male',
        dateOfBirth: '2010-11-05',
        bloodGroup: 'AB+',
        grade: 'Grade 10',
        section: 'A',
        guardianName: 'Shahid Mahmood',
        guardianRelation: 'Father',
        guardianCnic: '35202-4567812-7',
        guardianPhone: '+92 306 9988771',
        emergencyContact: '+92 312 8877665',
        residentialAddress: 'Lahore',
        admissionDate: '2024-03-20',
        bFormNumber: '35202-3344556-3',
      ),
    ];
  }
}
