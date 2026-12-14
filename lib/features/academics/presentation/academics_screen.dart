import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/responsive/responsive_layout.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/liquid_glass.dart';
import '../../auth/domain/user_role.dart';
import '../../auth/presentation/auth_provider.dart';
import '../../students/presentation/students_provider.dart';
import '../domain/attendance_model.dart';
import 'academics_provider.dart';
import 'create_homework_dialog.dart';
import 'new_substitution_dialog.dart';

class AcademicsScreen extends ConsumerStatefulWidget {
  const AcademicsScreen({super.key});

  @override
  ConsumerState<AcademicsScreen> createState() => _AcademicsScreenState();
}

class _AcademicsScreenState extends ConsumerState<AcademicsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authUser = ref.watch(authProvider).user;
    final academicsState = ref.watch(academicsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final canPostHomework = authUser?.role == UserRole.teacher ||
        authUser?.role == UserRole.vicePrincipal ||
        authUser?.role == UserRole.principal ||
        authUser?.role == UserRole.owner;

    final canManageSubstitutions = authUser?.role == UserRole.vicePrincipal ||
        authUser?.role == UserRole.principal ||
        authUser?.role == UserRole.owner;

    final isMobile = ResponsiveLayout.isMobile(context);
    final isTablet = ResponsiveLayout.isTablet(context);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: isMobile ? 12.0 : (isTablet ? 18.0 : 24.0),
          vertical: isMobile ? 12.0 : 20.0,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Screen Header
            Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Academics, Attendance & Curriculum',
                      style: TextStyle(
                        fontSize: isMobile ? 18 : 22,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (canPostHomework)
                      ElevatedButton.icon(
                        onPressed: () => CreateHomeworkDialog.show(context),
                        icon: const Icon(Icons.assignment_add, size: 16),
                        label: const Text('Post Homework'),
                      ),
                    if (canManageSubstitutions) ...[
                      const SizedBox(width: 10),
                      OutlinedButton.icon(
                        onPressed: () => NewSubstitutionDialog.show(context),
                        icon: const Icon(Icons.swap_horiz_rounded, size: 16),
                        label: const Text('Assign Substitution'),
                      ),
                    ],
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Tab Bar with Sliding Pill Animation
            LiquidGlassContainer(
              borderRadius: 16,
              padding: const EdgeInsets.all(4),
              child: TabBar(
                controller: _tabController,
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                dividerColor: Colors.transparent,
                indicatorSize: TabBarIndicatorSize.tab,
                indicator: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: AppColors.primary,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withAlpha(90),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                labelColor: Colors.white,
                unselectedLabelColor: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.lightTextSecondary,
                labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13),
                tabs: const [
                  Tab(
                    icon: Icon(Icons.how_to_reg_rounded, size: 18),
                    text: 'Daily Attendance',
                  ),
                  Tab(
                    icon: Icon(Icons.schedule_rounded, size: 18),
                    text: 'Timetable & Periods',
                  ),
                  Tab(
                    icon: Icon(Icons.menu_book_rounded, size: 18),
                    text: 'Homework & Tasks',
                  ),
                  Tab(
                    icon: Icon(Icons.supervisor_account_rounded, size: 18),
                    text: 'Supervision & Substitutions',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Tab Views
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  // Tab 1: Daily Attendance
                  _buildAttendanceView(context, academicsState, isDark),

                  // Tab 2: Timetable
                  _buildTimetableView(context, academicsState, isDark),

                  // Tab 3: Homework
                  _buildHomeworkView(context, academicsState, isDark),

                  // Tab 4: Substitutions
                  _buildSubstitutionsView(context, academicsState, isDark),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAttendanceView(
    BuildContext context,
    AcademicsState state,
    bool isDark,
  ) {
    final session = state.activeSession;

    return Column(
      children: [
        // Class Selector & Quick Stats Bar
        LiquidGlassContainer(
          borderRadius: 16,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          child: Row(
            children: [
              const Icon(Icons.class_rounded, color: AppColors.primaryLight, size: 22),
              const SizedBox(width: 12),
              const Text(
                'Class:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
              const SizedBox(width: 8),
              DropdownButton<String>(
                value: state.selectedGrade,
                underline: const SizedBox(),
                items: ['Grade 10', 'Grade 9', 'Grade 8']
                    .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                    .toList(),
                onChanged: (val) {
                  if (val != null) {
                    ref
                        .read(academicsProvider.notifier)
                        .selectClass(val, state.selectedSection);
                  }
                },
              ),
              const SizedBox(width: 16),
              const Text(
                'Section:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
              const SizedBox(width: 8),
              DropdownButton<String>(
                value: state.selectedSection,
                underline: const SizedBox(),
                items: ['A', 'B']
                    .map((s) => DropdownMenuItem(value: s, child: Text('Section $s')))
                    .toList(),
                onChanged: (val) {
                  if (val != null) {
                    ref
                        .read(academicsProvider.notifier)
                        .selectClass(state.selectedGrade, val);
                  }
                },
              ),
              const Spacer(),
              if (session != null) ...[
                _buildAttendancePill('Present: ${session.presentCount}', AppColors.success),
                const SizedBox(width: 8),
                _buildAttendancePill('Absent: ${session.absentCount}', AppColors.error),
                const SizedBox(width: 8),
                _buildAttendancePill('Late: ${session.lateCount}', AppColors.warning),
                const SizedBox(width: 8),
                _buildAttendancePill('Leave: ${session.leaveCount}', AppColors.info),
                const SizedBox(width: 16),
                OutlinedButton.icon(
                  onPressed: () {
                    ref.read(academicsProvider.notifier).markAllPresent(session.id);
                  },
                  icon: const Icon(Icons.done_all_rounded, size: 16),
                  label: const Text('Mark All Present'),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Student Attendance List
        Expanded(
          child: session == null
              ? Center(
                  child: LiquidGlassContainer(
                    borderRadius: 20,
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.playlist_add_check_rounded,
                            size: 40, color: AppColors.primaryLight),
                        const SizedBox(height: 12),
                        Text(
                          'No Attendance Roster for ${state.selectedGrade}-${state.selectedSection}',
                          style: const TextStyle(
                              fontSize: 15, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Click below to initialize and start marking attendance for today\'s class section.',
                          style: TextStyle(fontSize: 12, color: Colors.grey),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: () {
                            ref
                                .read(academicsProvider.notifier)
                                .initializeAttendanceSession(
                                  state.selectedGrade,
                                  state.selectedSection,
                                  ref.read(authProvider).user?.name ?? 'Teacher',
                                  ref.read(studentsProvider).students,
                                );
                          },
                          icon: const Icon(Icons.add_circle_outline_rounded,
                              size: 18),
                          label: const Text('Initialize Today\'s Roster'),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.separated(
                  itemCount: session.records.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final record = session.records[index];
                    return _buildStudentAttendanceTile(
                      context,
                      session.id,
                      record,
                      isDark,
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildAttendancePill(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withAlpha(20),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withAlpha(60)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildStudentAttendanceTile(
    BuildContext context,
    String sessionId,
    StudentAttendanceRecord record,
    bool isDark,
  ) {
    return LiquidGlassContainer(
      borderRadius: 14,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.primaryLight.withAlpha(25),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              record.rollNumber,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: AppColors.primaryLight,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  record.studentName,
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                ),
                if (record.remarks != null)
                  Text(
                    'Remarks: ${record.remarks}',
                    style: const TextStyle(fontSize: 11, color: Colors.grey, fontStyle: FontStyle.italic),
                  ),
              ],
            ),
          ),

          // Attendance Quick Status Buttons (P, A, L, LV)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: AttendanceStatus.values.map((status) {
              final isSelected = record.status == status;
              return Padding(
                padding: const EdgeInsets.only(left: 6),
                child: InkWell(
                  onTap: () {
                    ref.read(academicsProvider.notifier).updateStudentAttendance(
                          sessionId,
                          record.studentId,
                          status,
                        );
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? status.color
                          : status.color.withAlpha(isDark ? 20 : 15),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: status.color.withAlpha(isSelected ? 255 : 60),
                        width: isSelected ? 1.5 : 1,
                      ),
                    ),
                    child: Text(
                      status.shortCode,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: isSelected ? Colors.white : status.color,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildTimetableView(
    BuildContext context,
    AcademicsState state,
    bool isDark,
  ) {
    final periods = state.timetablePeriods;

    return ListView.separated(
      itemCount: periods.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final period = periods[index];
        return LiquidGlassContainer(
          borderRadius: 16,
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight.withAlpha(25),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    'P${period.periodNumber}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryLight,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      period.subject,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      period.timeSlot,
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark
                            ? AppColors.darkTextSecondary
                            : AppColors.lightTextSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.person_outline_rounded, size: 16, color: Colors.grey),
                        const SizedBox(width: 6),
                        Text(
                          period.teacherName,
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Icon(Icons.room_outlined, size: 16, color: Colors.grey),
                        const SizedBox(width: 6),
                        Text(
                          period.roomNumber,
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark
                                ? AppColors.darkTextSecondary
                                : AppColors.lightTextSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (period.hasSubstitution)
                LiquidGlassBadge(
                  label: period.substituteTeacherName ?? 'Substituted',
                  color: AppColors.secondary,
                  icon: Icons.swap_horiz_rounded,
                )
              else
                const LiquidGlassBadge(
                  label: 'Scheduled',
                  color: AppColors.success,
                  icon: Icons.check_circle_outline,
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHomeworkView(
    BuildContext context,
    AcademicsState state,
    bool isDark,
  ) {
    final homeworks = state.homeworks;

    return ListView.separated(
      itemCount: homeworks.length,
      separatorBuilder: (_, _) => const SizedBox(height: 14),
      itemBuilder: (context, index) {
        final hw = homeworks[index];
        final progress = hw.totalStudents > 0
            ? hw.submittedCount / hw.totalStudents
            : 0.0;

        return LiquidGlassContainer(
          borderRadius: 18,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight.withAlpha(20),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${hw.subject} • ${hw.grade}-${hw.section}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryLight,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      const Icon(Icons.event_rounded, size: 15, color: Colors.grey),
                      const SizedBox(width: 6),
                      Text(
                        'Due: ${hw.dueDate}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                hw.title,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                hw.description,
                style: TextStyle(
                  fontSize: 12,
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.lightTextSecondary,
                ),
              ),
              const SizedBox(height: 16),

              // Submission progress bar
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Submissions: ${hw.submittedCount} / ${hw.totalStudents} (${(progress * 100).toInt()}%)',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                  Text(
                    'Reviewed: ${hw.reviewedCount}',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: progress,
                backgroundColor: isDark ? Colors.black26 : Colors.black12,
                color: AppColors.primaryLight,
                minHeight: 6,
                borderRadius: BorderRadius.circular(3),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSubstitutionsView(
    BuildContext context,
    AcademicsState state,
    bool isDark,
  ) {
    final substitutions = state.substitutions;

    return ListView.separated(
      itemCount: substitutions.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final sub = substitutions[index];
        return LiquidGlassContainer(
          borderRadius: 16,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.secondary.withAlpha(25),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.swap_horiz_rounded,
                        color: AppColors.secondary, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${sub.subject} (${sub.grade}-${sub.section})',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '${sub.period} • Date: ${sub.date}',
                          style: TextStyle(
                            fontSize: 11,
                            color: isDark
                                ? AppColors.darkTextSecondary
                                : AppColors.lightTextSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const LiquidGlassBadge(
                    label: 'VP Approved',
                    color: AppColors.secondary,
                    icon: Icons.verified_rounded,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Divider(),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Original Teacher', style: TextStyle(fontSize: 11, color: Colors.grey)),
                        const SizedBox(height: 2),
                        Text(sub.originalTeacher, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                      ],
                    ),
                  ),
                  const Icon(Icons.arrow_forward_rounded, size: 16, color: Colors.grey),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text('Relief / Substitute Teacher', style: TextStyle(fontSize: 11, color: Colors.grey)),
                        const SizedBox(height: 2),
                        Text(sub.substituteTeacher, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: AppColors.secondary)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                'Reason: ${sub.reason}',
                style: const TextStyle(fontSize: 11, fontStyle: FontStyle.italic, color: Colors.grey),
              ),
            ],
          ),
        );
      },
    );
  }
}
