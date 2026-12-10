import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/responsive/responsive_layout.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/liquid_glass.dart';
import 'examinations_provider.dart';
import 'report_card_dialog.dart';

class ExaminationsScreen extends ConsumerStatefulWidget {
  const ExaminationsScreen({super.key});

  @override
  ConsumerState<ExaminationsScreen> createState() => _ExaminationsScreenState();
}

class _ExaminationsScreenState extends ConsumerState<ExaminationsScreen>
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
    final examState = ref.watch(examinationsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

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
            // Header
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
                      'Examinations, Grading & Report Cards',
                      style: TextStyle(
                        fontSize: isMobile ? 18 : 22,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Exam date sheets, seating plans, gradebook entry & gazette report cards',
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
                ElevatedButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Date sheet published to student & parent portals.'),
                        backgroundColor: AppColors.examControllerBadge,
                      ),
                    );
                  },
                  icon: const Icon(Icons.campaign_rounded, size: 16),
                  label: const Text('Publish Term Date Sheet'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.examControllerBadge,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Tab Bar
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
                tabs: const [
                  Tab(icon: Icon(Icons.calendar_month_rounded, size: 18), text: 'Exam Date Sheet'),
                  Tab(icon: Icon(Icons.edit_note_rounded, size: 18), text: 'Marks Entry & Gradebook'),
                  Tab(icon: Icon(Icons.assessment_rounded, size: 18), text: 'Report Cards & Gazette'),
                  Tab(icon: Icon(Icons.tune_rounded, size: 18), text: 'Grading Scales'),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Filter Bar
            LiquidGlassContainer(
              borderRadius: 14,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  const Icon(Icons.filter_list_rounded, size: 18, color: AppColors.primaryLight),
                  const SizedBox(width: 8),
                  const Text('Examination Term:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  const SizedBox(width: 8),
                  DropdownButton<String>(
                    value: examState.selectedTerm,
                    underline: const SizedBox(),
                    items: ['Mid-Term Examinations 2026', 'First Term Examination 2026', 'Annual Examination 2026-27']
                        .map((t) => DropdownMenuItem(value: t, child: Text(t, style: const TextStyle(fontSize: 12))))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) {
                        ref.read(examinationsProvider.notifier).setTerm(val);
                      }
                    },
                  ),
                  const SizedBox(width: 20),
                  const Text('Class:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  const SizedBox(width: 8),
                  DropdownButton<String>(
                    value: examState.selectedGrade,
                    underline: const SizedBox(),
                    items: ['Grade 10', 'Grade 9', 'Grade 8']
                        .map((g) => DropdownMenuItem(value: g, child: Text(g, style: const TextStyle(fontSize: 12))))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) {
                        ref.read(examinationsProvider.notifier).setGrade(val);
                      }
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Tab Views
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildDateSheetTab(context, examState, isDark),
                  _buildMarksEntryTab(context, examState, isDark),
                  _buildReportCardsTab(context, examState, isDark),
                  _buildGradingScalesTab(context, isDark),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateSheetTab(
    BuildContext context,
    ExaminationsState state,
    bool isDark,
  ) {
    final schedules = state.filteredSchedules;

    return ListView.separated(
      itemCount: schedules.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final item = schedules[index];
        return LiquidGlassContainer(
          borderRadius: 16,
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.examControllerBadge.withAlpha(20),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.examControllerBadge.withAlpha(50)),
                ),
                child: Column(
                  children: [
                    Text(
                      item.date.split('-').last,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppColors.examControllerBadge,
                      ),
                    ),
                    const Text('NOV/DEC', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.grey)),
                  ],
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.subject, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 2),
                    Text(
                      '${item.time} • ${item.roomHall}',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('Max Marks: ${item.totalMarks}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  Text('Passing Marks: ${item.passingMarks}', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                ],
              ),
              const SizedBox(width: 16),
              const LiquidGlassBadge(label: 'Verified', color: AppColors.success, icon: Icons.check_circle_rounded),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMarksEntryTab(
    BuildContext context,
    ExaminationsState state,
    bool isDark,
  ) {
    final reportCards = state.filteredReportCards;

    return ListView.separated(
      itemCount: reportCards.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final rc = reportCards[index];
        return LiquidGlassContainer(
          borderRadius: 16,
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: AppColors.primaryLight.withAlpha(30),
                    child: Text(rc.studentName.substring(0, 1), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                  ),
                  const SizedBox(width: 12),
                  Text(rc.studentName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  const SizedBox(width: 8),
                  Text('(${rc.rollNumber})', style: const TextStyle(color: Colors.grey, fontSize: 13)),
                  const Spacer(),
                  Text(
                    'Total: ${rc.totalObtained.toInt()} / ${rc.grandTotal.toInt()} (${rc.overallPercentage.toStringAsFixed(1)}%)',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Divider(),
              const SizedBox(height: 8),
              Wrap(
                spacing: 12,
                runSpacing: 10,
                children: rc.subjectMarks.map((sm) {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(15),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.lightGlassBorder),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(sm.subjectName, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                        const SizedBox(width: 8),
                        Text(
                          '${sm.obtainedMarks.toInt()}/${sm.totalMarks.toInt()}',
                          style: TextStyle(fontWeight: FontWeight.bold, color: sm.gradeColor, fontSize: 12),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildReportCardsTab(
    BuildContext context,
    ExaminationsState state,
    bool isDark,
  ) {
    final reportCards = state.filteredReportCards;

    return ListView.separated(
      itemCount: reportCards.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final rc = reportCards[index];
        return LiquidGlassContainer(
          borderRadius: 18,
          padding: const EdgeInsets.all(20),
          onTap: () => ReportCardDialog.show(context, rc),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: rc.overallGradeColor.withAlpha(25),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: rc.overallGradeColor.withAlpha(80)),
                ),
                child: Center(
                  child: Text(
                    rc.overallGrade,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: rc.overallGradeColor,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(rc.studentName, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 2),
                    Text(
                      '${rc.grNumber}  •  Roll: ${rc.rollNumber}  •  ${rc.grade}-${rc.section}',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${rc.totalObtained.toInt()} / ${rc.grandTotal.toInt()} (${rc.overallPercentage.toStringAsFixed(1)}%)',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    Text(rc.classPosition, style: const TextStyle(fontSize: 12, color: AppColors.ownerBadge, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              const LiquidGlassBadge(label: 'Principal Approved', color: AppColors.success, icon: Icons.verified_rounded),
              const SizedBox(width: 12),
              const Icon(Icons.chevron_right_rounded, size: 20, color: Colors.grey),
            ],
          ),
        );
      },
    );
  }

  Widget _buildGradingScalesTab(BuildContext context, bool isDark) {
    final scales = [
      {'range': '90% - 100%', 'grade': 'A+', 'desc': 'Outstanding Academic Distinction', 'color': AppColors.success},
      {'range': '80% - 89%', 'grade': 'A', 'desc': 'Excellent Academic Mastery', 'color': AppColors.success},
      {'range': '70% - 79%', 'grade': 'B', 'desc': 'Good Solid Understanding', 'color': AppColors.info},
      {'range': '60% - 69%', 'grade': 'C', 'desc': 'Satisfactory Passing Standard', 'color': AppColors.info},
      {'range': '50% - 59%', 'grade': 'D', 'desc': 'Pass - Needs Additional Tutoring', 'color': AppColors.warning},
      {'range': 'Below 50%', 'grade': 'F', 'desc': 'Unsatisfactory - Academic Recovery Required', 'color': AppColors.error},
    ];

    return ListView.separated(
      itemCount: scales.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final s = scales[index];
        final col = s['color'] as Color;

        return LiquidGlassContainer(
          borderRadius: 14,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: col.withAlpha(25),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: col.withAlpha(60)),
                ),
                child: Center(
                  child: Text(
                    s['grade'] as String,
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: col),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                flex: 2,
                child: Text(
                  s['range'] as String,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
              ),
              Expanded(
                flex: 3,
                child: Text(
                  s['desc'] as String,
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
