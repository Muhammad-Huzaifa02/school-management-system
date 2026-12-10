import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/liquid_glass.dart';
import '../../../core/responsive/responsive_layout.dart';
import '../../auth/domain/user_role.dart';
import '../../auth/presentation/auth_provider.dart';
import '../domain/student_model.dart';
import '../domain/student_status.dart';
import 'students_provider.dart';
import 'student_detail_dialog.dart';
import 'new_admission_dialog.dart';

class StudentsScreen extends ConsumerStatefulWidget {
  const StudentsScreen({super.key});

  @override
  ConsumerState<StudentsScreen> createState() => _StudentsScreenState();
}

class _StudentsScreenState extends ConsumerState<StudentsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authUser = ref.watch(authProvider).user;
    final studentsState = ref.watch(studentsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final canRegisterAdmission = authUser?.role == UserRole.admissionsOfficer ||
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
            // Screen Header with Title & Action Button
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
                      'Student & Admissions Management',
                      style: TextStyle(
                        fontSize: isMobile ? 18 : 22,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Centralized enrollment, verification, and student lifecycle',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark
                            ? AppColors.darkTextSecondary
                            : AppColors.lightTextSecondary,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 2,
                    ),
                  ],
                ),
                if (canRegisterAdmission)
                  ElevatedButton.icon(
                    onPressed: () => NewAdmissionDialog.show(context),
                    icon: const Icon(Icons.person_add_alt_1_rounded, size: 18),
                    label: const Text('New Admission Application'),
                  ),
              ],
            ),
            const SizedBox(height: 20),

            // Navigation Tabs with Liquid Glass Styling
            LiquidGlassContainer(
              borderRadius: 14,
              padding: const EdgeInsets.all(6),
              child: TabBar(
                controller: _tabController,
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                dividerColor: Colors.transparent,
                indicatorSize: TabBarIndicatorSize.tab,
                indicator: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: AppColors.primaryLight.withAlpha(isDark ? 60 : 35),
                  border: Border.all(
                    color: AppColors.primaryLight.withAlpha(100),
                  ),
                ),
                labelColor: isDark ? Colors.white : AppColors.primary,
                unselectedLabelColor: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.lightTextSecondary,
                labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                tabs: [
                  Tab(
                    icon: const Icon(Icons.people_outline, size: 18),
                    text: 'Student Directory (${studentsState.students.length})',
                  ),
                  Tab(
                    icon: const Icon(Icons.hourglass_top_rounded, size: 18),
                    text: 'Admissions Pipeline (${studentsState.applications.length})',
                  ),
                  Tab(
                    icon: const Icon(Icons.pie_chart_outline_rounded, size: 18),
                    text: 'Enrollment Capacity & Metrics',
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
                  // Tab 1: Student Directory
                  _buildStudentDirectory(context, studentsState, isDark),

                  // Tab 2: Admissions Pipeline
                  _buildAdmissionsPipeline(context, studentsState, authUser, isDark),

                  // Tab 3: Metrics & Analytics
                  _buildCapacityMetrics(context, studentsState, isDark),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStudentDirectory(
    BuildContext context,
    StudentsState state,
    bool isDark,
  ) {
    final students = state.filteredStudents;

    return Column(
      children: [
        // Search & Filter Bar
        Row(
          children: [
            Expanded(
              child: TextField(
                onChanged: (val) {
                  ref.read(studentsProvider.notifier).setSearchQuery(val);
                },
                decoration: const InputDecoration(
                  hintText: 'Search by Student Name, Roll #, GR #, or Guardian...',
                  prefixIcon: Icon(Icons.search_rounded, size: 20),
                  isDense: true,
                ),
              ),
            ),
            const SizedBox(width: 14),
            // Grade Dropdown Filter
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E293B) : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isDark
                      ? AppColors.darkGlassBorder
                      : AppColors.lightGlassBorder,
                ),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: state.selectedGradeFilter,
                  items: [
                    'All',
                    'Grade 10',
                    'Grade 9',
                    'Grade 8',
                    'Grade 7',
                    'Grade 6',
                    'Grade 5',
                  ]
                      .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) {
                      ref.read(studentsProvider.notifier).setGradeFilter(val);
                    }
                  },
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Students Table / Card List
        Expanded(
          child: students.isEmpty
              ? Center(
                  child: Text(
                    'No students found matching your criteria.',
                    style: TextStyle(
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.lightTextSecondary,
                    ),
                  ),
                )
              : ListView.separated(
                  itemCount: students.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final student = students[index];
                    return _buildStudentTile(context, student, isDark);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildStudentTile(
    BuildContext context,
    StudentModel student,
    bool isDark,
  ) {
    return LiquidGlassContainer(
      borderRadius: 16,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      onTap: () => StudentDetailDialog.show(context, student),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: AppColors.primaryLight.withAlpha(35),
            child: Text(
              student.fullName.substring(0, 1),
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: AppColors.primaryLight,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  student.fullName,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${student.grNumber}  •  Roll: ${student.rollNumber}',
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
          if (ResponsiveLayout.isDesktop(context)) ...[
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${student.grade} - ${student.section}',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    'Father: ${student.guardianName}',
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
            Expanded(
              flex: 2,
              child: Row(
                children: [
                  Icon(
                    Icons.check_circle_outline,
                    size: 14,
                    color: student.attendanceRate >= 90
                        ? AppColors.success
                        : AppColors.warning,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${student.attendanceRate}% Attendance',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: student.attendanceRate >= 90
                          ? AppColors.success
                          : AppColors.warning,
                    ),
                  ),
                ],
              ),
            ),
          ],
          LiquidGlassBadge(
            label: student.feeStatus,
            color: student.feeStatus == 'Paid'
                ? AppColors.success
                : (student.feeStatus == 'Pending'
                    ? AppColors.warning
                    : AppColors.error),
          ),
          const SizedBox(width: 12),
          const Icon(Icons.chevron_right_rounded, size: 20, color: Colors.grey),
        ],
      ),
    );
  }

  Widget _buildAdmissionsPipeline(
    BuildContext context,
    StudentsState state,
    dynamic authUser,
    bool isDark,
  ) {
    final applications = state.filteredApplications;

    return ListView.separated(
      itemCount: applications.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final app = applications[index];
        return _buildApplicationCard(context, app, authUser, isDark);
      },
    );
  }

  Widget _buildApplicationCard(
    BuildContext context,
    AdmissionApplicationModel app,
    dynamic authUser,
    bool isDark,
  ) {
    final canVerify = (authUser?.role == UserRole.admissionsOfficer ||
            authUser?.role == UserRole.principal ||
            authUser?.role == UserRole.owner) &&
        !app.documentsVerified;

    final canApprove = (authUser?.role == UserRole.principal ||
            authUser?.role == UserRole.owner) &&
        app.documentsVerified &&
        !app.principalApproved;

    final canEnroll = (authUser?.role == UserRole.admissionsOfficer ||
            authUser?.role == UserRole.principal ||
            authUser?.role == UserRole.owner) &&
        app.principalApproved &&
        app.stage != AdmissionStage.enrolled;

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
                  app.applicationNumber,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryLight,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                app.applicantName,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '•  Applying for ${app.appliedGrade}',
                style: TextStyle(
                  fontSize: 13,
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.lightTextSecondary,
                ),
              ),
              const Spacer(),
              LiquidGlassBadge(
                label: app.stage.displayName,
                color: app.stage.color,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Guardian: ${app.guardianName}  |  Phone: ${app.guardianPhone}  |  CNIC: ${app.guardianCnic}  |  Submitted: ${app.submissionDate}',
            style: TextStyle(
              fontSize: 12,
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.lightTextSecondary,
            ),
          ),
          if (app.reviewerNotes != null) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withAlpha(15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Notes: ${app.reviewerNotes}',
                style: const TextStyle(fontSize: 11, fontStyle: FontStyle.italic),
              ),
            ),
          ],
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 8),

          // Stage Workflow Actions (SRS Section 8 & Authority boundaries)
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (canVerify)
                ElevatedButton.icon(
                  onPressed: () {
                    ref.read(studentsProvider.notifier).verifyDocuments(app.id);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Documents verified by Admissions Desk.'),
                        backgroundColor: AppColors.info,
                      ),
                    );
                  },
                  icon: const Icon(Icons.verified_user_rounded, size: 16),
                  label: const Text('Verify Documents (Admissions Desk)'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accent,
                  ),
                ),
              if (canApprove) ...[
                const SizedBox(width: 10),
                ElevatedButton.icon(
                  onPressed: () {
                    ref
                        .read(studentsProvider.notifier)
                        .approveByPrincipal(app.id);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Admission officially approved by Principal.'),
                        backgroundColor: AppColors.secondary,
                      ),
                    );
                  },
                  icon: const Icon(Icons.approval_rounded, size: 16),
                  label: const Text('Grant Principal Approval'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.secondary,
                  ),
                ),
              ],
              if (canEnroll) ...[
                const SizedBox(width: 10),
                ElevatedButton.icon(
                  onPressed: () {
                    ref.read(studentsProvider.notifier).enrollApplication(app.id);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                            'Student ${app.applicantName} enrolled with official GR and Roll Number!'),
                        backgroundColor: AppColors.success,
                      ),
                    );
                  },
                  icon: const Icon(Icons.how_to_reg_rounded, size: 16),
                  label: const Text('Enroll & Issue Roll #'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.success,
                  ),
                ),
              ],
              if (app.stage == AdmissionStage.enrolled)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.success.withAlpha(20),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.check_circle_rounded,
                          size: 16, color: AppColors.success),
                      SizedBox(width: 6),
                      Text(
                        'Enrolled into Active Directory',
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: AppColors.success),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCapacityMetrics(
    BuildContext context,
    StudentsState state,
    bool isDark,
  ) {
    const totalCapacity = 2000; // As per SRS section 1.1
    final enrolledCount = state.students.length;
    final utilization = (enrolledCount / totalCapacity * 100).toStringAsFixed(1);

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LiquidGlassContainer(
            borderRadius: 20,
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Institutional Capacity Overview (Swiss Science School)',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                LinearProgressIndicator(
                  value: enrolledCount / totalCapacity,
                  backgroundColor: isDark ? Colors.black26 : Colors.black12,
                  color: AppColors.primaryLight,
                  minHeight: 12,
                  borderRadius: BorderRadius.circular(6),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Current Enrollment: $enrolledCount Students',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      'Max Capacity: $totalCapacity ($utilization% Filled)',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryLight,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Grade Distribution Summary
          const Text(
            'Enrollment Breakdown by Level',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildMetricTile(
                  'Secondary (9 - 10)',
                  '5 Active Sections',
                  Icons.school_rounded,
                  AppColors.primaryLight,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: _buildMetricTile(
                  'Middle (6 - 8)',
                  '6 Active Sections',
                  Icons.menu_book_rounded,
                  AppColors.secondary,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: _buildMetricTile(
                  'Primary (1 - 5)',
                  '8 Active Sections',
                  Icons.child_care_rounded,
                  AppColors.accent,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricTile(
      String title, String subtitle, IconData icon, Color color) {
    return LiquidGlassContainer(
      borderRadius: 16,
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withAlpha(25),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style:
                    const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(fontSize: 11, color: Colors.grey),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
