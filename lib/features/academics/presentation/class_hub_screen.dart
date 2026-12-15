import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/responsive/responsive_layout.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/liquid_glass.dart';
import '../../examinations/presentation/class_grades_screen.dart';
import 'class_attendance_sessions_screen.dart';
import 'class_analytics_screen.dart';

/// Screen 1: Class Hub Screen for Teachers.
/// Opened when a teacher clicks any Assigned Term Class Card (e.g., Grade 10-A Physics).
/// Offers 2 primary options: "Attendance & Roster" and "Grades & Marks".
class ClassHubScreen extends ConsumerWidget {
  final String grade;
  final String section;
  final String subject;

  const ClassHubScreen({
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
        builder: (context) => ClassHubScreen(
          grade: grade,
          section: section,
          subject: subject,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isMobile = ResponsiveLayout.isMobile(context);

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text('$subject — $grade-$section'),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(isMobile ? 14 : 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Class Banner Header
            LiquidGlassContainer(
              borderRadius: 20,
              padding: const EdgeInsets.all(22),
              gradient: LinearGradient(
                colors: [
                  AppColors.primaryLight.withAlpha(isDark ? 40 : 25),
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
                    child: const Icon(Icons.school_rounded,
                        color: AppColors.primaryLight, size: 30),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$subject ($grade — Section $section)',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Academic Session 2026 • Science & Curriculum Wing',
                          style: TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            const Text(
              'Select Management Action',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.2,
              ),
            ),
            const SizedBox(height: 14),

            // Option 1: Attendance & Roster Card
            LiquidGlassCard(
              borderRadius: 18,
              padding: const EdgeInsets.all(20),
              accentColor: AppColors.success,
              surfaceColor: isDark ? const Color(0xFF1E293B) : Colors.white,
              onTap: () => ClassAttendanceSessionsScreen.navigateTo(
                context,
                grade: grade,
                section: section,
                subject: subject,
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.success.withAlpha(30),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.fact_check_rounded,
                        color: AppColors.success, size: 28),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Attendance & Roster',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: isDark ? Colors.white : const Color(0xFF0F172A),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'View dates list (past, today & future) and mark student attendance (P, A).',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: isDark
                                ? AppColors.darkTextSecondary
                                : const Color(0xFF475569),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.arrow_forward_ios_rounded,
                      size: 16, color: AppColors.success),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Option 2: Grades & Marks Card
            LiquidGlassCard(
              borderRadius: 18,
              padding: const EdgeInsets.all(20),
              accentColor: AppColors.primary,
              surfaceColor: isDark ? const Color(0xFF1E293B) : Colors.white,
              onTap: () => ClassGradesScreen.navigateTo(
                context,
                grade: grade,
                section: section,
                subject: subject,
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withAlpha(30),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.assessment_rounded,
                        color: AppColors.primary, size: 28),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Grades & Marks Entry',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: isDark ? Colors.white : const Color(0xFF0F172A),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Enter, review, and lock examination marks for all enrolled students.',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: isDark
                                ? AppColors.darkTextSecondary
                                : const Color(0xFF475569),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.arrow_forward_ios_rounded,
                      size: 16, color: AppColors.primary),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Option 3: Class Performance & Attendance Analytics Card
            LiquidGlassCard(
              borderRadius: 18,
              padding: const EdgeInsets.all(20),
              accentColor: AppColors.secondary,
              surfaceColor: isDark ? const Color(0xFF1E293B) : Colors.white,
              onTap: () => ClassAnalyticsScreen.navigateTo(
                context,
                grade: grade,
                section: section,
                subject: subject,
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.secondary.withAlpha(30),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.insights_rounded,
                        color: AppColors.secondary, size: 28),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Class Performance & Analytics',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: isDark ? Colors.white : const Color(0xFF0F172A),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'View 12-tier grade buckets, Top 5 Honor Roll position holders & 1-tap parent risk alerts.',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: isDark
                                ? AppColors.darkTextSecondary
                                : const Color(0xFF475569),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.arrow_forward_ios_rounded,
                      size: 16, color: AppColors.secondary),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
