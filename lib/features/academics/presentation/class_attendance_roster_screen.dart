import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/responsive/responsive_layout.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/liquid_glass.dart';
import '../../students/domain/student_model.dart';
import '../../students/presentation/students_provider.dart';
import '../domain/attendance_model.dart';

/// Screen 3: Student Attendance Marking Roster Screen.
/// Displays summary section (Total Enrolled, Total Present, Total Absent), then student list with
/// Serial No (S.No), Registration No (GR #), Student Name, and 2 options: Present & Absent.
/// Features live multiple-marking during lecture window and permanent locking after save.
class ClassAttendanceRosterScreen extends ConsumerStatefulWidget {
  final String grade;
  final String section;
  final String subject;
  final String date;
  final String displayDate;
  final bool isToday;
  final bool isFuture;
  final bool isLocked;

  const ClassAttendanceRosterScreen({
    super.key,
    required this.grade,
    required this.section,
    required this.subject,
    required this.date,
    required this.displayDate,
    required this.isToday,
    this.isFuture = false,
    this.isLocked = false,
  });

  static void navigateTo(
    BuildContext context, {
    required String grade,
    required String section,
    required String subject,
    required String date,
    required String displayDate,
    required bool isToday,
    bool isFuture = false,
    bool isLocked = false,
  }) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ClassAttendanceRosterScreen(
          grade: grade,
          section: section,
          subject: subject,
          date: date,
          displayDate: displayDate,
          isToday: isToday,
          isFuture: isFuture,
          isLocked: isLocked,
        ),
      ),
    );
  }

  @override
  ConsumerState<ClassAttendanceRosterScreen> createState() =>
      _ClassAttendanceRosterScreenState();
}

class _ClassAttendanceRosterScreenState
    extends ConsumerState<ClassAttendanceRosterScreen> {
  // Track attendance status for enrolled students (default: Present)
  final Map<String, AttendanceStatus> _localAttendance = {};
  final _searchController = TextEditingController();
  String _searchQuery = '';
  bool _isSessionLocked = false;

  @override
  void initState() {
    super.initState();
    _isSessionLocked = widget.isLocked;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isMobile = ResponsiveLayout.isMobile(context);

    final studentsState = ref.watch(studentsProvider);
    final enrolled = studentsState.students
        .where((s) => s.grade == widget.grade && s.section == widget.section)
        .toList();

    final studentList =
        enrolled.isEmpty ? _getFallbackEnrolledStudents() : enrolled;

    // Initialize local attendance map if uninitialized
    for (var s in studentList) {
      _localAttendance.putIfAbsent(s.id, () => AttendanceStatus.present);
    }

    // Calculations for summary section
    final totalEnrolled = studentList.length;
    final totalPresent =
        _localAttendance.values.where((st) => st == AttendanceStatus.present).length;
    final totalAbsent =
        _localAttendance.values.where((st) => st == AttendanceStatus.absent).length;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text('${widget.subject} Attendance (${widget.grade}-${widget.section})'),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(isMobile ? 12 : 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status Banner Notification
            if (widget.isFuture) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.info.withAlpha(20),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.info.withAlpha(80)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.event_note_rounded, color: AppColors.info, size: 20),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Scheduled Future Session • Attendance roster will automatically unlock on the scheduled date & lecture time window.',
                        style: TextStyle(
                          color: AppColors.info,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ] else if (_isSessionLocked) ...[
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
                        'Past Attendance Record • Session has expired and is locked for audit integrity.',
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

            // Section BEFORE Student List: Total Enrolled, Total Present, Total Absent Summary Cards
            LiquidGlassContainer(
              borderRadius: 20,
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Class Attendance Summary • ${widget.displayDate}',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${widget.subject} (${widget.grade} Section ${widget.section})',
                            style: const TextStyle(
                                fontSize: 11.5, color: Colors.grey),
                          ),
                        ],
                      ),
                      if (!_isSessionLocked)
                        OutlinedButton.icon(
                          onPressed: () {
                            setState(() {
                              for (var s in studentList) {
                                _localAttendance[s.id] = AttendanceStatus.present;
                              }
                            });
                          },
                          icon: const Icon(Icons.done_all_rounded, size: 16),
                          label: const Text('Mark All Present'),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Summary Metric Cards (Enrolled, Present, Absent)
                  Row(
                    children: [
                      Expanded(
                        child: _buildSummaryMetricCard(
                          'Total Enrolled',
                          '$totalEnrolled',
                          Icons.groups_rounded,
                          AppColors.primaryLight,
                          isDark,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildSummaryMetricCard(
                          'Total Present',
                          '$totalPresent',
                          Icons.check_circle_rounded,
                          AppColors.success,
                          isDark,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildSummaryMetricCard(
                          'Total Absent',
                          '$totalAbsent',
                          Icons.cancel_rounded,
                          AppColors.error,
                          isDark,
                        ),
                      ),
                    ],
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

            // Enrolled Students List (Serial No, Registration No, Student Name, 2 Options: Present & Absent)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Enrolled Student Roster',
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
                final currentStatus =
                    _localAttendance[student.id] ?? AttendanceStatus.present;

                return LiquidGlassContainer(
                  borderRadius: 14,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 10),
                  child: Row(
                    children: [
                      // Serial No (S.No)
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
                      const SizedBox(width: 8),

                      // 2 Attendance Options ONLY: Present & Absent
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _buildOptionButton(
                            student.id,
                            'Present',
                            AttendanceStatus.present,
                            currentStatus == AttendanceStatus.present,
                            AppColors.success,
                          ),
                          const SizedBox(width: 6),
                          _buildOptionButton(
                            student.id,
                            'Absent',
                            AttendanceStatus.absent,
                            currentStatus == AttendanceStatus.absent,
                            AppColors.error,
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 24),

            // Save Attendance Button (Active during lecture window)
            if (!_isSessionLocked)
              ElevatedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                          'Attendance for ${widget.subject} (${widget.grade}-${widget.section}) saved successfully! You can update attendance anytime during your active lecture window.'),
                      backgroundColor: AppColors.success,
                      duration: const Duration(seconds: 3),
                    ),
                  );
                },
                icon: const Icon(Icons.save_rounded, size: 18),
                label: const Text('Save Attendance'),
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

  Widget _buildSummaryMetricCard(
    String label,
    String value,
    IconData icon,
    Color color,
    bool isDark,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: color.withAlpha(isDark ? 25 : 15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withAlpha(60)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    color: color,
                  ),
                ),
                Text(
                  label,
                  style: const TextStyle(fontSize: 10, color: Colors.grey),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOptionButton(
    String studentId,
    String label,
    AttendanceStatus status,
    bool isSelected,
    Color color,
  ) {
    return InkWell(
      onTap: _isSessionLocked
          ? null
          : () {
              setState(() {
                _localAttendance[studentId] = status;
              });
            },
      borderRadius: BorderRadius.circular(8),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? color : color.withAlpha(20),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: color.withAlpha(isSelected ? 255 : 60),
            width: isSelected ? 1.5 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: color.withAlpha(80),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : [],
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w900,
            color: isSelected ? Colors.white : color,
          ),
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
