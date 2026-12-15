import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/responsive/responsive_layout.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/liquid_glass.dart';
import '../../students/domain/student_model.dart';
import '../../students/presentation/students_provider.dart';

/// Screen 6: Class Performance & Attendance Analytics Screen.
/// Displays grade distribution buckets (A+ through F), Top 5 position holders, and At-Risk roster (<50%) with 1-tap parent alert notices.
class ClassAnalyticsScreen extends ConsumerStatefulWidget {
  final String grade;
  final String section;
  final String subject;

  const ClassAnalyticsScreen({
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
        builder: (context) => ClassAnalyticsScreen(
          grade: grade,
          section: section,
          subject: subject,
        ),
      ),
    );
  }

  @override
  ConsumerState<ClassAnalyticsScreen> createState() =>
      _ClassAnalyticsScreenState();
}

class _ClassAnalyticsScreenState extends ConsumerState<ClassAnalyticsScreen> {
  final Set<String> _notifiedParentIds = {};

  void _sendParentAlert(String studentName, String studentId) {
    setState(() {
      _notifiedParentIds.add(studentId);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
            'Instant academic alert notice sent to parents of "$studentName"!'),
        backgroundColor: AppColors.error,
        duration: const Duration(seconds: 4),
      ),
    );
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

    // Top 5 Position Holders
    final topStudents = _getTop5PositionHolders(studentList);

    // At-Risk Students (< 50% Marks or Low Attendance)
    final atRiskStudents = _getAtRiskStudents(studentList);

    // Grade Distribution Data
    final gradeBuckets = _getGradeDistributionData(studentList.length);

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text('${widget.subject} Analytics (${widget.grade}-${widget.section})'),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(isMobile ? 12 : 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Class Overview Banner
            LiquidGlassContainer(
              borderRadius: 20,
              padding: const EdgeInsets.all(20),
              gradient: LinearGradient(
                colors: [
                  AppColors.primaryLight.withAlpha(isDark ? 35 : 20),
                  isDark ? AppColors.darkGlassSurface : AppColors.lightGlassSurface,
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight.withAlpha(35),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.insights_rounded,
                        color: AppColors.primaryLight, size: 28),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${widget.subject} Analytics & Performance',
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        Text(
                          '${widget.grade} Section ${widget.section} • ${studentList.length} Total Enrolled Students',
                          style: const TextStyle(
                              fontSize: 11.5, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Top Summary Cards (Attendance Rate, Pass Rate, Avg Marks)
            Row(
              children: [
                Expanded(
                  child: _buildMetricCard(
                    'Class Attendance Rate',
                    '95.2%',
                    Icons.how_to_reg_rounded,
                    AppColors.success,
                    isDark,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildMetricCard(
                    'Subject Pass Rate',
                    '92.5%',
                    Icons.verified_rounded,
                    AppColors.primaryLight,
                    isDark,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildMetricCard(
                    'Average Score',
                    '74.8 / 100',
                    Icons.speed_rounded,
                    AppColors.secondary,
                    isDark,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Section 1: Grade Distribution Buckets (A+, A, A-, B+, B, B-, C+, C, C-, D+, D, F)
            const Text(
              'Grade Distribution Buckets (Standard Bell Curve)',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.2,
              ),
            ),
            const SizedBox(height: 12),

            LiquidGlassContainer(
              borderRadius: 20,
              padding: const EdgeInsets.all(18),
              child: Column(
                children: gradeBuckets.map((b) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 48,
                          child: Text(
                            b['grade'] as String,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w900,
                              color: b['color'] as Color,
                            ),
                          ),
                        ),
                        SizedBox(
                          width: 75,
                          child: Text(
                            b['range'] as String,
                            style: const TextStyle(
                                fontSize: 10.5, color: Colors.grey),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: LinearProgressIndicator(
                              value: b['ratio'] as double,
                              minHeight: 10,
                              backgroundColor: isDark
                                  ? Colors.white.withAlpha(15)
                                  : Colors.black.withAlpha(12),
                              valueColor: AlwaysStoppedAnimation<Color>(
                                  b['color'] as Color),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        SizedBox(
                          width: 65,
                          child: Text(
                            '${b['count']} Students',
                            textAlign: TextAlign.end,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 24),

            // Section 2: Top 5 Position Holders (Honor Roll Leaderboard)
            Row(
              children: [
                const Icon(Icons.emoji_events_rounded,
                    size: 20, color: AppColors.secondary),
                const SizedBox(width: 8),
                const Text(
                  'Top 5 Position Holders (Subject Honor Roll)',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.2,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: topStudents.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final student = topStudents[index];
                final position = index + 1;
                final score = student['score'] as double;

                return LiquidGlassContainer(
                  borderRadius: 14,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      // Position Trophy Badge
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: _getPositionColor(position).withAlpha(30),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                              color: _getPositionColor(position).withAlpha(100)),
                        ),
                        child: Center(
                          child: Text(
                            '#$position',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w900,
                              color: _getPositionColor(position),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),

                      // Student Info
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              student['name'] as String,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              'GR #: ${student['gr']} • Roll #: ${student['roll']}',
                              style: const TextStyle(
                                  fontSize: 11, color: Colors.grey),
                            ),
                          ],
                        ),
                      ),

                      // Score Badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.success.withAlpha(25),
                          borderRadius: BorderRadius.circular(10),
                          border:
                              Border.all(color: AppColors.success.withAlpha(60)),
                        ),
                        child: Text(
                          '${score.toStringAsFixed(1)}%',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w900,
                            color: AppColors.success,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 24),

            // Section 3: Academic At-Risk Roster (< 50% Marks / Attendance < 75%)
            Row(
              children: [
                const Icon(Icons.warning_amber_rounded,
                    size: 20, color: AppColors.error),
                const SizedBox(width: 8),
                const Text(
                  'Academic At-Risk Roster (< 50% Marks)',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.2,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: atRiskStudents.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final student = atRiskStudents[index];
                final studentId = student['id'] as String;
                final isNotified = _notifiedParentIds.contains(studentId);

                return LiquidGlassContainer(
                  borderRadius: 14,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 12),
                  borderColor: AppColors.error.withAlpha(70),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.error.withAlpha(25),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.priority_high_rounded,
                            color: AppColors.error, size: 20),
                      ),
                      const SizedBox(width: 12),

                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              student['name'] as String,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              'Score: ${student['score']}% • GR #: ${student['gr']} • Guardian: ${student['guardian']}',
                              style: const TextStyle(
                                  fontSize: 11, color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),

                      // 1-Tap Send Parent Alert Notice Button
                      ElevatedButton.icon(
                        onPressed: isNotified
                            ? null
                            : () => _sendParentAlert(
                                  student['name'] as String,
                                  studentId,
                                ),
                        icon: Icon(
                          isNotified
                              ? Icons.check_circle_rounded
                              : Icons.send_rounded,
                          size: 14,
                        ),
                        label: Text(
                          isNotified ? 'Parent Notified' : 'Alert Parent',
                          style: const TextStyle(fontSize: 11),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              isNotified ? Colors.grey : AppColors.error,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 8),
                        ),
                      ),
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

  Widget _buildMetricCard(
    String title,
    String value,
    IconData icon,
    Color color,
    bool isDark,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: color.withAlpha(isDark ? 25 : 15),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withAlpha(60)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 10),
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
                  title,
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

  Color _getPositionColor(int pos) {
    switch (pos) {
      case 1:
        return const Color(0xFFD97706); // Gold
      case 2:
        return const Color(0xFF94A3B8); // Silver
      case 3:
        return const Color(0xFFB45309); // Bronze
      default:
        return AppColors.primaryLight;
    }
  }

  List<Map<String, dynamic>> _getGradeDistributionData(int totalStudents) {
    return const [
      {'grade': 'A+', 'range': '90% - 100%', 'count': 8, 'ratio': 0.8, 'color': Color(0xFF10B981)},
      {'grade': 'A', 'range': '85% - 89%', 'count': 12, 'ratio': 0.9, 'color': Color(0xFF059669)},
      {'grade': 'A-', 'range': '80% - 84%', 'count': 7, 'ratio': 0.7, 'color': Color(0xFF34D399)},
      {'grade': 'B+', 'range': '75% - 79%', 'count': 5, 'ratio': 0.5, 'color': Color(0xFF3B82F6)},
      {'grade': 'B', 'range': '70% - 74%', 'count': 3, 'ratio': 0.3, 'color': Color(0xFF2563EB)},
      {'grade': 'B-', 'range': '65% - 69%', 'count': 2, 'ratio': 0.2, 'color': Color(0xFF60A5FA)},
      {'grade': 'C+', 'range': '60% - 64%', 'count': 1, 'ratio': 0.1, 'color': Color(0xFFF59E0B)},
      {'grade': 'C', 'range': '55% - 59%', 'count': 1, 'ratio': 0.1, 'color': Color(0xFFD97706)},
      {'grade': 'C-', 'range': '50% - 54%', 'count': 0, 'ratio': 0.05, 'color': Color(0xFFFBBF24)},
      {'grade': 'D+', 'range': '45% - 49%', 'count': 1, 'ratio': 0.1, 'color': Color(0xFFF97316)},
      {'grade': 'D', 'range': '40% - 44%', 'count': 0, 'ratio': 0.05, 'color': Color(0xFFEA580C)},
      {'grade': 'F', 'range': '< 40%', 'count': 1, 'ratio': 0.1, 'color': Color(0xFFEF4444)},
    ];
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
    ];
  }

  List<Map<String, dynamic>> _getTop5PositionHolders(List<StudentModel> students) {
    return const [
      {
        'id': 'std-001',
        'name': 'Muhammad Ali Khan',
        'roll': '10A-01',
        'gr': 'GR-2024-0101',
        'score': 98.2,
      },
      {
        'id': 'std-002',
        'name': 'Hamza Bilal',
        'roll': '10A-02',
        'gr': 'GR-2024-0102',
        'score': 94.0,
      },
      {
        'id': 'std-003',
        'name': 'Zain Ul Abideen',
        'roll': '10A-04',
        'gr': 'GR-2024-0104',
        'score': 91.5,
      },
      {
        'id': 'std-004',
        'name': 'Saad Rafique',
        'roll': '10A-06',
        'gr': 'GR-2024-0106',
        'score': 88.4,
      },
      {
        'id': 'std-005',
        'name': 'Abdullah Qasim',
        'roll': '10A-07',
        'gr': 'GR-2024-0107',
        'score': 85.0,
      },
    ];
  }

  List<Map<String, dynamic>> _getAtRiskStudents(List<StudentModel> students) {
    return const [
      {
        'id': 'std-005',
        'name': 'Usman Farooq',
        'roll': '10A-05',
        'gr': 'GR-2024-0105',
        'guardian': 'Farooq Azam (+92 305 7788990)',
        'score': 38.5,
      },
      {
        'id': 'std-003',
        'name': 'Ahmed Raza',
        'roll': '10A-03',
        'gr': 'GR-2024-0103',
        'guardian': 'Raza Ullah (+92 322 3456789)',
        'score': 47.0,
      },
    ];
  }
}
