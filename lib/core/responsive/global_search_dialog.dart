import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/finance/domain/fee_challan_model.dart';
import '../../features/finance/presentation/finance_provider.dart';
import '../../features/library/presentation/library_provider.dart';
import '../../features/staff/presentation/staff_provider.dart';
import '../../features/students/presentation/students_provider.dart';
import '../../features/transport/presentation/transport_provider.dart';
import '../theme/app_colors.dart';
import '../theme/liquid_glass.dart';

class GlobalSearchDialog extends ConsumerStatefulWidget {
  const GlobalSearchDialog({super.key});

  @override
  ConsumerState<GlobalSearchDialog> createState() => _GlobalSearchDialogState();
}

class _GlobalSearchDialogState extends ConsumerState<GlobalSearchDialog> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final students = ref.watch(studentsProvider).students;
    final staff = ref.watch(staffProvider).staffList;
    final challans = ref.watch(financeProvider).challans;
    final books = ref.watch(libraryProvider).books;
    final routes = ref.watch(transportProvider).routes;

    final q = _query.trim().toLowerCase();
    final results = <_SearchHit>[];

    if (q.isNotEmpty) {
      for (final s in students) {
        if (s.fullName.toLowerCase().contains(q) ||
            s.grNumber.toLowerCase().contains(q) ||
            s.rollNumber.toLowerCase().contains(q)) {
          results.add(_SearchHit(
            title: s.fullName,
            subtitle: '${s.grNumber} • ${s.grade} (${s.section})',
            module: 'Student',
            route: '/students',
            icon: Icons.school_rounded,
            color: AppColors.primary,
          ));
        }
      }
      for (final m in staff) {
        if (m.fullName.toLowerCase().contains(q) ||
            m.staffId.toLowerCase().contains(q) ||
            m.designation.toLowerCase().contains(q)) {
          results.add(_SearchHit(
            title: m.fullName,
            subtitle: '${m.staffId} • ${m.designation}',
            module: 'Staff',
            route: '/staff',
            icon: Icons.badge_rounded,
            color: AppColors.accent,
          ));
        }
      }
      for (final c in challans) {
        if (c.challanNumber.toLowerCase().contains(q) ||
            c.studentName.toLowerCase().contains(q)) {
          results.add(_SearchHit(
            title: '${c.challanNumber} — ${c.studentName}',
            subtitle: 'PKR ${c.totalPayable.toStringAsFixed(0)} • ${c.status.displayName}',
            module: 'Finance',
            route: '/finance',
            icon: Icons.receipt_long_rounded,
            color: AppColors.warning,
          ));
        }
      }
      for (final b in books) {
        if (b.title.toLowerCase().contains(q) ||
            b.author.toLowerCase().contains(q) ||
            b.accessionNumber.toLowerCase().contains(q)) {
          results.add(_SearchHit(
            title: b.title,
            subtitle: '${b.accessionNumber} • ${b.author}',
            module: 'Library',
            route: '/library',
            icon: Icons.local_library_rounded,
            color: AppColors.info,
          ));
        }
      }
      for (final r in routes) {
        if (r.routeName.toLowerCase().contains(q) ||
            r.stops.any((stop) => stop.toLowerCase().contains(q))) {
          results.add(_SearchHit(
            title: r.routeName,
            subtitle: '${r.busAssigned} • ${r.stops.length} stops',
            module: 'Transport',
            route: '/transport',
            icon: Icons.directions_bus_rounded,
            color: AppColors.success,
          ));
        }
      }
    }

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560, maxHeight: 540),
        child: LiquidGlassContainer(
          borderRadius: 24,
          blur: 24,
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              TextField(
                autofocus: true,
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                  hintText:
                      'Search Students, Staff, Challans, Books, Bus Routes...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: q.isEmpty
                    ? const Center(
                        child: Text(
                          'Type a name, GR#, Challan#, Book title, or Bus stop...',
                          style: TextStyle(color: Colors.grey),
                        ),
                      )
                    : results.isEmpty
                        ? const Center(
                            child: Text(
                              'No matching records found across portals.',
                              style: TextStyle(color: Colors.grey),
                            ),
                          )
                        : ListView.separated(
                            itemCount: results.length,
                            separatorBuilder: (_, _) =>
                                const Divider(height: 1),
                            itemBuilder: (ctx, i) {
                              final hit = results[i];
                              return ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: hit.color.withAlpha(25),
                                  child: Icon(hit.icon,
                                      color: hit.color, size: 18),
                                ),
                                title: Text(hit.title,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14)),
                                subtitle: Text(hit.subtitle,
                                    style: const TextStyle(fontSize: 12)),
                                trailing: LiquidGlassBadge(
                                    label: hit.module, color: hit.color),
                                onTap: () {
                                  Navigator.pop(context);
                                  context.go(hit.route);
                                },
                              );
                            },
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SearchHit {
  final String title;
  final String subtitle;
  final String module;
  final String route;
  final IconData icon;
  final Color color;

  const _SearchHit({
    required this.title,
    required this.subtitle,
    required this.module,
    required this.route,
    required this.icon,
    required this.color,
  });
}
