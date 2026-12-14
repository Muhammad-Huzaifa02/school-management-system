import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/responsive/responsive_layout.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/liquid_glass.dart';
import '../../auth/presentation/auth_provider.dart';
import '../../students/presentation/students_provider.dart';
import 'academics_provider.dart';
import 'class_attendance_roster_screen.dart';

/// Screen 2: Attendance Date Sessions List Screen.
/// Displays a list of attendance dates (Past, Present Today, and Future) for the selected class.
class ClassAttendanceSessionsScreen extends ConsumerWidget {
  final String grade;
  final String section;
  final String subject;

  const ClassAttendanceSessionsScreen({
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
        builder: (context) => ClassAttendanceSessionsScreen(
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
    final user = ref.watch(authProvider).user;
    final students = ref.watch(studentsProvider).students;

    final todayStr = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final todayFormatted = DateFormat('EEEE, MMM d, yyyy').format(DateTime.now());

    // Generate list of dates (Past, Present Today, Future)
    final dateSessions = _generateDateSessions(todayStr);

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text('Attendance Sessions — $grade-$section'),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(isMobile ? 14 : 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Banner
            LiquidGlassContainer(
              borderRadius: 20,
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.success.withAlpha(25),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.calendar_today_rounded,
                        color: AppColors.success, size: 26),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$subject ($grade-$section)',
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          'Today: $todayFormatted',
                          style: const TextStyle(
                              fontSize: 11.5, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () {
                      ref
                          .read(academicsProvider.notifier)
                          .initializeAttendanceSession(
                            grade,
                            section,
                            user?.name ?? 'Teacher',
                            students,
                          );

                      ClassAttendanceRosterScreen.navigateTo(
                        context,
                        grade: grade,
                        section: section,
                        subject: subject,
                        date: todayStr,
                        displayDate: todayFormatted,
                        isToday: true,
                      );
                    },
                    icon: const Icon(Icons.add_circle_outline_rounded, size: 16),
                    label: const Text('Open Today\'s Roster'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.success,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            const Text(
              'Attendance Sessions by Date (Past, Present & Future)',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.2,
              ),
            ),
            const SizedBox(height: 12),

            // Sessions List by Date
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: dateSessions.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final session = dateSessions[index];
                final isToday = session['isToday'] as bool;
                final isFuture = session['isFuture'] as bool;

                return LiquidGlassCard(
                  borderRadius: 16,
                  padding: const EdgeInsets.all(16),
                  accentColor: isToday
                      ? AppColors.success
                      : (isFuture
                          ? AppColors.info
                          : AppColors.primaryLight),
                  onTap: () {
                    if (isToday) {
                      ref
                          .read(academicsProvider.notifier)
                          .initializeAttendanceSession(
                            grade,
                            section,
                            user?.name ?? 'Teacher',
                            students,
                          );
                    }

                    ClassAttendanceRosterScreen.navigateTo(
                      context,
                      grade: grade,
                      section: section,
                      subject: subject,
                      date: session['date'] as String,
                      displayDate: session['displayDate'] as String,
                      isToday: isToday,
                      isFuture: isFuture,
                      isLocked: !isToday,
                    );
                  },
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: isToday
                              ? AppColors.success.withAlpha(30)
                              : (isFuture
                                  ? AppColors.info.withAlpha(20)
                                  : isDark
                                      ? Colors.white.withAlpha(15)
                                      : Colors.black.withAlpha(10)),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          isToday
                              ? Icons.event_available_rounded
                              : (isFuture
                                  ? Icons.event_note_rounded
                                  : Icons.event_repeat_rounded),
                          color: isToday
                              ? AppColors.success
                              : (isFuture ? AppColors.info : Colors.grey),
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 14),

                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  session['displayDate'] as String,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                    color: isToday ? AppColors.success : null,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                if (isToday)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: AppColors.success.withAlpha(30),
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                          color: AppColors.success.withAlpha(80)),
                                    ),
                                    child: const Text(
                                      'Current Day (Active)',
                                      style: TextStyle(
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.success,
                                      ),
                                    ),
                                  )
                                else if (isFuture)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: AppColors.info.withAlpha(30),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Text(
                                      'Scheduled Future',
                                      style: TextStyle(
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.info,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              isToday
                                  ? 'Click to open and mark today\'s attendance'
                                  : (isFuture
                                      ? 'Scheduled session roster'
                                      : 'Archived attendance record'),
                              style: const TextStyle(
                                  fontSize: 11, color: Colors.grey),
                            ),
                          ],
                        ),
                      ),

                      const Icon(Icons.arrow_forward_ios_rounded,
                          size: 14, color: AppColors.success),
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

  List<Map<String, dynamic>> _generateDateSessions(String todayStr) {
    final now = DateTime.now();
    final formatter = DateFormat('EEEE, MMM d, yyyy');

    return [
      {
        'date': todayStr,
        'displayDate': 'Today: ${formatter.format(now)}',
        'isToday': true,
        'isFuture': false,
      },
      {
        'date': DateFormat('yyyy-MM-dd').format(now.add(const Duration(days: 1))),
        'displayDate': formatter.format(now.add(const Duration(days: 1))),
        'isToday': false,
        'isFuture': true,
      },
      {
        'date': DateFormat('yyyy-MM-dd').format(now.subtract(const Duration(days: 1))),
        'displayDate': formatter.format(now.subtract(const Duration(days: 1))),
        'isToday': false,
        'isFuture': false,
      },
      {
        'date': DateFormat('yyyy-MM-dd').format(now.subtract(const Duration(days: 2))),
        'displayDate': formatter.format(now.subtract(const Duration(days: 2))),
        'isToday': false,
        'isFuture': false,
      },
    ];
  }
}
