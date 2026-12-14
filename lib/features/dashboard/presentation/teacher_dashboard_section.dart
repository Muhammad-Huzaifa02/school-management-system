import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/liquid_glass.dart';
import '../../academics/presentation/academics_provider.dart';
import '../../academics/presentation/class_hub_screen.dart';
import '../../auth/domain/user_model.dart';
import '../../examinations/presentation/marks_entry_dialog.dart';
import '../../staff/presentation/apply_leave_dialog.dart';
import '../../students/presentation/students_provider.dart';

/// Redesigned Teacher Portal Dashboard Component.
/// Displays today's lecture schedule with time, venue & subject, and assigned term class cards with 1-tap attendance & marks entry.
class TeacherDashboardSection extends ConsumerWidget {
  final UserModel user;
  final bool isDark;

  const TeacherDashboardSection({
    super.key,
    required this.user,
    required this.isDark,
  });

  void _showClassActionOptions(
    BuildContext context,
    WidgetRef ref,
    String grade,
    String section,
    String subject,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return LiquidGlassContainer(
          borderRadius: 24,
          padding: const EdgeInsets.all(24),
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
                    child: const Icon(Icons.school_rounded,
                        color: AppColors.primary, size: 24),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$subject — $grade-$section',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          'Select action for $grade Section $section',
                          style: const TextStyle(
                              fontSize: 12, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Action 1: Mark Attendance
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  ref.read(academicsProvider.notifier).initializeAttendanceSession(
                        grade,
                        section,
                        user.name,
                        ref.read(studentsProvider).students,
                      );
                  // Open Academics screen tab
                },
                icon: const Icon(Icons.check_circle_rounded, size: 20),
                label: Text('Mark Attendance for $grade-$section'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.success,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
              const SizedBox(height: 12),

              // Action 2: Add / Enter Exam Marks
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  MarksEntryDialog.show(
                    context,
                    grade: grade,
                    section: section,
                    subject: subject,
                  );
                },
                icon: const Icon(Icons.edit_note_rounded, size: 20),
                label: Text('Add / Enter Marks for $subject'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final assignedClasses = _getAssignedClassesForTeacher(user.name);
    final todayLectures = _getTodayLecturesForTeacher(user.name);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Title & Apply for Leave Header
        Wrap(
          spacing: 10,
          runSpacing: 8,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.schedule_rounded,
                    size: 20, color: AppColors.primaryLight),
                const SizedBox(width: 8),
                const Text(
                  'Today\'s Class & Lecture Schedule',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight.withAlpha(20),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.primaryLight.withAlpha(50)),
                  ),
                  child: Text(
                    '${todayLectures.length} Scheduled',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryLight,
                    ),
                  ),
                ),
              ],
            ),
            ElevatedButton.icon(
              onPressed: () => ApplyLeaveDialog.show(context),
              icon: const Icon(Icons.event_busy_rounded, size: 16),
              label: const Text('Apply for Faculty Leave'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Timeline of Today's Lectures
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: todayLectures.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final lec = todayLectures[index];
            final isNext = index == 0;

            return LiquidGlassContainer(
              borderRadius: 16,
              padding: const EdgeInsets.all(14),
              borderColor: isNext
                  ? AppColors.primaryLight.withAlpha(120)
                  : AppColors.lightGlassBorder,
              child: Row(
                children: [
                  // Period Icon Box
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: isNext
                          ? AppColors.primaryLight.withAlpha(35)
                          : isDark
                              ? Colors.white.withAlpha(15)
                              : Colors.black.withAlpha(10),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isNext
                            ? AppColors.primaryLight
                            : Colors.transparent,
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'P${lec['period']}',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                            color: isNext
                                ? AppColors.primaryLight
                                : (isDark ? Colors.white : Colors.black),
                          ),
                        ),
                        Text(
                          lec['time'] as String,
                          style: const TextStyle(
                              fontSize: 9, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),

                  // Lecture Details (Subject, Class, Room Venue)
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              lec['subject'] as String,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withAlpha(20),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '${lec['grade']}-${lec['section']}',
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            const Icon(Icons.room_rounded,
                                size: 12, color: Colors.grey),
                            const SizedBox(width: 4),
                            Text(
                              lec['venue'] as String,
                              style: const TextStyle(
                                  fontSize: 11, color: Colors.grey),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Quick Action Button
                  IconButton(
                    icon: const Icon(Icons.arrow_forward_ios_rounded,
                        size: 14, color: AppColors.primaryLight),
                    onPressed: () => _showClassActionOptions(
                      context,
                      ref,
                      lec['grade'] as String,
                      lec['section'] as String,
                      lec['subject'] as String,
                    ),
                    tooltip: 'Open Class Actions',
                  ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 24),

        // Section Title: My Assigned Term Classes (Cards / Tiles)
        Row(
          children: [
            const Icon(Icons.class_rounded,
                size: 20, color: AppColors.primaryLight),
            const SizedBox(width: 8),
            const Text(
              'My Assigned Term Classes & Subjects',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.2,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Grid of Class Cards / Tiles
        LayoutBuilder(builder: (context, constraints) {
          final crossAxisCount = constraints.maxWidth > 700 ? 3 : 2;

          return GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: assignedClasses.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              mainAxisExtent: 115,
            ),
            itemBuilder: (context, index) {
              final cls = assignedClasses[index];

              return LiquidGlassCard(
                borderRadius: 16,
                padding: const EdgeInsets.all(14),
                accentColor: AppColors.primaryLight,
                onTap: () => ClassHubScreen.navigateTo(
                  context,
                  grade: cls['grade'] as String,
                  section: cls['section'] as String,
                  subject: cls['subject'] as String,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.primaryLight.withAlpha(30),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '${cls['grade']}-${cls['section']}',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              color: AppColors.primaryLight,
                            ),
                          ),
                        ),
                        const Icon(Icons.more_vert_rounded,
                            size: 16, color: Colors.grey),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          cls['subject'] as String,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${cls['enrolledCount']} Students Enrolled',
                          style: const TextStyle(
                              fontSize: 10.5, color: Colors.grey),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        const Icon(Icons.check_circle_outline_rounded,
                            size: 12, color: AppColors.success),
                        const SizedBox(width: 4),
                        const Text(
                          'Mark Attendance / Entry',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: AppColors.success,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          );
        }),
      ],
    );
  }

  List<Map<String, dynamic>> _getTodayLecturesForTeacher(String teacherName) {
    return [
      {
        'period': 1,
        'time': '08:00 AM',
        'subject': 'Physics',
        'grade': 'Grade 10',
        'section': 'A',
        'venue': 'Room 204 (Science Wing)',
      },
      {
        'period': 2,
        'time': '08:45 AM',
        'subject': 'Mathematics',
        'grade': 'Grade 10',
        'section': 'A',
        'venue': 'Room 204 (Relief Period)',
      },
      {
        'period': 5,
        'time': '11:30 AM',
        'subject': 'Science & Physics',
        'grade': 'Grade 9',
        'section': 'B',
        'venue': 'Science Lab 2',
      },
    ];
  }

  List<Map<String, dynamic>> _getAssignedClassesForTeacher(String teacherName) {
    return [
      {
        'subject': 'Physics',
        'grade': 'Grade 10',
        'section': 'A',
        'enrolledCount': 40,
      },
      {
        'subject': 'Science',
        'grade': 'Grade 9',
        'section': 'B',
        'enrolledCount': 35,
      },
      {
        'subject': 'Mathematics',
        'grade': 'Grade 10',
        'section': 'A',
        'enrolledCount': 40,
      },
    ];
  }
}
