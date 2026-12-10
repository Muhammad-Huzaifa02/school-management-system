import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/responsive/responsive_layout.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/liquid_glass.dart';
import 'library_provider.dart';
import 'issue_book_dialog.dart';

class LibraryScreen extends ConsumerStatefulWidget {
  const LibraryScreen({super.key});

  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final libState = ref.watch(libraryProvider);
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
                      'Library & Resource Center',
                      style: TextStyle(
                        fontSize: isMobile ? 18 : 22,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Accession cataloging, QR circulation, borrowing & overdue fine ledger',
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
                  onPressed: () => IssueBookDialog.show(context),
                  icon: const Icon(Icons.qr_code_scanner_rounded, size: 16),
                  label: const Text('Issue Volume (Scan QR)'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.librarianBadge,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Metrics Bar
            Row(
              children: [
                Expanded(
                  child: _buildMetricTile(
                    'Total Volumes',
                    '${libState.totalVolumes} Books',
                    Icons.local_library_rounded,
                    AppColors.librarianBadge,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: _buildMetricTile(
                    'In Circulation',
                    '${libState.activeIssuedCount} Books',
                    Icons.import_contacts_rounded,
                    AppColors.primaryLight,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: _buildMetricTile(
                    'Overdue Returns',
                    '${libState.overdueCount} Alerts',
                    Icons.warning_amber_rounded,
                    AppColors.error,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: _buildMetricTile(
                    'Daily Borrowing Rate',
                    '94.2%',
                    Icons.trending_up_rounded,
                    AppColors.success,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Tabs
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
                  Tab(icon: const Icon(Icons.menu_book_rounded, size: 18), text: 'Catalog & Holdings (${libState.books.length})'),
                  Tab(icon: const Icon(Icons.swap_horiz_rounded, size: 18), text: 'Active Circulation & Returns (${libState.circulations.length})'),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Tab Views
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildCatalogTab(context, libState, isDark),
                  _buildCirculationTab(context, libState, isDark),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricTile(String title, String val, IconData icon, Color color) {
    return LiquidGlassContainer(
      borderRadius: 16,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withAlpha(20),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(val, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
              Text(title, style: const TextStyle(fontSize: 11, color: Colors.grey)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCatalogTab(
    BuildContext context,
    LibraryState state,
    bool isDark,
  ) {
    final books = state.filteredBooks;

    return Column(
      children: [
        TextField(
          onChanged: (val) => ref.read(libraryProvider.notifier).setSearchQuery(val),
          decoration: const InputDecoration(
            hintText: 'Search by Book Title, Author, Accession #, or Subject...',
            prefixIcon: Icon(Icons.search_rounded, size: 20),
            isDense: true,
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: ListView.separated(
            itemCount: books.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final book = books[index];
              return LiquidGlassContainer(
                borderRadius: 16,
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.librarianBadge.withAlpha(20),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        book.accessionNumber,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.librarianBadge,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 3,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(book.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                          const SizedBox(height: 2),
                          Text(
                            'Author: ${book.author}  •  ${book.category}',
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                            ),
                          ),
                          Text('Shelf: ${book.shelfLocation}', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                        ],
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        'Available: ${book.availableCopies} / ${book.totalCopies}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: book.isAvailable ? AppColors.success : AppColors.error,
                        ),
                      ),
                    ),
                    ElevatedButton(
                      onPressed: book.isAvailable
                          ? () => IssueBookDialog.show(context, book: book)
                          : null,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      ),
                      child: const Text('Issue Volume', style: TextStyle(fontSize: 12)),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCirculationTab(
    BuildContext context,
    LibraryState state,
    bool isDark,
  ) {
    final circulations = state.circulations;

    return ListView.separated(
      itemCount: circulations.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final circ = circulations[index];
        return LiquidGlassContainer(
          borderRadius: 16,
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: circ.isReturned
                      ? AppColors.success.withAlpha(20)
                      : (circ.fineAmount > 0
                          ? AppColors.error.withAlpha(20)
                          : AppColors.info.withAlpha(20)),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  circ.isReturned ? Icons.check_circle_rounded : Icons.bookmark_rounded,
                  color: circ.isReturned
                      ? AppColors.success
                      : (circ.fineAmount > 0 ? AppColors.error : AppColors.info),
                  size: 22,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(circ.bookTitle, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    const SizedBox(height: 2),
                    Text(
                      'Borrower: ${circ.studentName} (${circ.rollNumber})  •  Acc: ${circ.accessionNumber}',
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
                    Text('Due: ${circ.dueDate}', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                    if (circ.fineAmount > 0)
                      Text(
                        'Fine: PKR ${circ.fineAmount.toInt()} (Overdue)',
                        style: const TextStyle(fontSize: 11, color: AppColors.error, fontWeight: FontWeight.bold),
                      ),
                  ],
                ),
              ),
              if (!circ.isReturned)
                ElevatedButton(
                  onPressed: () {
                    ref.read(libraryProvider.notifier).returnBook(circ.id);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Volume "${circ.bookTitle}" returned to stock.'),
                        backgroundColor: AppColors.success,
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    backgroundColor: AppColors.success,
                  ),
                  child: const Text('Check-In / Return', style: TextStyle(fontSize: 12)),
                )
              else
                const LiquidGlassBadge(label: 'Returned to Shelf', color: AppColors.success, icon: Icons.done_all_rounded),
            ],
          ),
        );
      },
    );
  }
}
