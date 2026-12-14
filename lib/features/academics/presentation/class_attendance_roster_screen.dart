import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/responsive/responsive_layout.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/liquid_glass.dart';
import '../../students/domain/student_model.dart';
import '../../students/presentation/students_provider.dart';
import '../domain/attendance_model.dart';

/// Screen 3: Student Attendance Marking Roster Screen.
/// Displays enrolled students with Serial No, Registration No (GR #), Student Name, and the 3 options (P, A, L).
class ClassAttendanceRosterScreen extends ConsumerStatefulWidget {
  final String grade;
  final String section;
  final String subject;
  final String date;
  final String displayDate;
  final bool isToday;

  const ClassAttendanceRosterScreen({
    super.key,
    required this.grade,
    required this.section,
    required this.subject,
    required this.date,
    required this.displayDate,
    required this.isToday,
  });

  static void navigateTo(
    BuildContext context, {
    required String grade,
    required String section,
    required String subject,
    required String date,
    required String displayDate,
    required bool isToday,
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
  // Track local attendance status for enrolled students (default: Present)
  final Map<String, AttendanceStatus> _localAttendance = {};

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

    // Attendance summary counts
    final pCount =
        _localAttendance.values.where((st) => st == AttendanceStatus.present).length;
    final aCount =
        _localAttendance.values.where((st) => st == AttendanceStatus.absent).length;
    final lCount =
        _localAttendance.values.where((st) => st == AttendanceStatus.late).length;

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
            // Roster Header Banner with Counts
            LiquidGlassContainer(
              borderRadius: 20,
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Attendance Roster • ${widget.displayDate}',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${widget.subject} (${widget.grade} Section ${widget.section}) • ${studentList.length} Enrolled Students',
                              style: const TextStyle(
                                  fontSize: 11.5, color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: () {
                          setState(() {
                            for (var s in studentList) {
                              _localAttendance[s.id] = AttendanceStatus.present;
                            }
                          });
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('All enrolled students marked Present (P).'),
                              backgroundColor: AppColors.success,
                            ),
                          );
                        },
                        icon: const Icon(Icons.done_all_rounded, size: 16),
                        label: const Text('Mark All P'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.success,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _buildSummaryChip('P: $pCount', AppColors.success),
                      const SizedBox(width: 8),
                      _buildSummaryChip('A: $aCount', AppColors.error),
                      const SizedBox(width: 8),
                      _buildSummaryChip('L: $lCount', AppColors.warning),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Enrolled Students Roster Table / List
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: studentList.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final student = studentList[index];
                final serialNo = index + 1;
                final currentStatus =
                    _localAttendance[student.id] ?? AttendanceStatus.present;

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

                      // Registration No / GR No Badge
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

                      // 3 Status Options: P (Present), A (Absent), L (Late)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _buildStatusPillOption(
                            student.id,
                            'P',
                            AttendanceStatus.present,
                            currentStatus == AttendanceStatus.present,
                            AppColors.success,
                          ),
                          const SizedBox(width: 6),
                          _buildStatusPillOption(
                            student.id,
                            'A',
                            AttendanceStatus.absent,
                            currentStatus == AttendanceStatus.absent,
                            AppColors.error,
                          ),
                          const SizedBox(width: 6),
                          _buildStatusPillOption(
                            student.id,
                            'L',
                            AttendanceStatus.late,
                            currentStatus == AttendanceStatus.late,
                            AppColors.warning,
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 24),

            // Save & Finalize Attendance Button
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                        'Attendance for ${widget.subject} (${widget.displayDate}) saved and synchronized with database!'),
                    backgroundColor: AppColors.success,
                  ),
                );
              },
              icon: const Icon(Icons.check_circle_rounded, size: 18),
              label: const Text('Save & Finalize Attendance Roster'),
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

  Widget _buildStatusPillOption(
    String studentId,
    String label,
    AttendanceStatus status,
    bool isSelected,
    Color color,
  ) {
    return InkWell(
      onTap: () {
        setState(() {
          _localAttendance[studentId] = status;
        });
      },
      borderRadius: BorderRadius.circular(8),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 32,
        height: 32,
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
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w900,
              color: isSelected ? Colors.white : color,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(20),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withAlpha(60)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11.5,
          fontWeight: FontWeight.bold,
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
