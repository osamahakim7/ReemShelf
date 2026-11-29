
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';

import '../providers/library_provider.dart';
import '../models/reading_entry.dart';
import '../theme/app_theme.dart';
import 'book_details_screen.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  static const Color completedColor = Color(0xFF287D60);
  static const Color readingColor = AppTheme.gold;
  static const Color waitingColor = Color(0xFFB6BDB7);

  @override
  Widget build(BuildContext context) {
    final library = context.watch<LibraryProvider>();
    final colors = Theme.of(context).colorScheme;

    final readingBooks = library.filterByStatus('Reading');

    final completionRate = library.totalBooks == 0
        ? 0.0
        : library.completedCount / library.totalBooks;

    if (library.isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 1100,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'EVERY PAGE COUNTS',
                  style: TextStyle(
                    color: AppTheme.gold,
                    fontSize: 11,
                    letterSpacing: 2,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  'Reading Progress',
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Celebrate every chapter of your journey.',
                ),

                if (library.storageError != null) ...[
                  const SizedBox(height: 16),
                  Text(
                    library.storageError!,
                    style: TextStyle(color: colors.error),
                  ),
                ],

                const SizedBox(height: 28),

                LayoutBuilder(
                  builder: (context, constraints) {
                    final columns =
                        constraints.maxWidth >= 750 ? 4 : 2;

                    return GridView.count(
                      crossAxisCount: columns,
                      shrinkWrap: true,
                      physics:
                          const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      mainAxisExtent: 145,
                      children: [
                        _statCard(
                          'Total books',
                          library.totalBooks,
                          Icons.auto_stories_outlined,
                        ),
                        _statCard(
                          'Currently reading',
                          library.readingCount,
                          Icons.menu_book_outlined,
                        ),
                        _statCard(
                          'Completed books',
                          library.completedCount,
                          Icons.check_circle_outline,
                        ),
                        _statCard(
                          'Pages read',
                          library.totalPagesRead,
                          Icons.layers_outlined,
                        ),
                      ],
                    );
                  },
                ),

                const SizedBox(height: 24),

                LayoutBuilder(
                  builder: (context, constraints) {
                    if (constraints.maxWidth >= 800) {
                      return Row(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _buildDistribution(
                              context,
                              library,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildOverview(
                              context,
                              library,
                              completionRate,
                            ),
                          ),
                        ],
                      );
                    }

                    return Column(
                      children: [
                        _buildDistribution(
                          context,
                          library,
                        ),
                        const SizedBox(height: 16),
                        _buildOverview(
                          context,
                          library,
                          completionRate,
                        ),
                      ],
                    );
                  },
                ),

                const SizedBox(height: 32),

                Text(
                  'Currently reading',
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  'Keep going. Your next chapter is waiting.',
                  style: TextStyle(
                    color: colors.onSurface.withValues(
                      alpha: 0.65,
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                if (readingBooks.isEmpty)
                  _buildEmptyReading(context)
                else
                  ...readingBooks.map(
                    (entry) => _readingBookCard(
                      context,
                      entry,
                    ),
                  ),

                const SizedBox(height: 30),

                _buildMotivation(context),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _statCard(
    String label,
    int value,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.primary,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            color: AppTheme.gold,
            size: 26,
          ),

          const SizedBox(height: 10),

          Text(
            '$value',
            style: GoogleFonts.playfairDisplay(
              fontSize: 30,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionCard(
    BuildContext context,
    Widget child,
  ) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: colors.outline.withValues(alpha: 0.12),
        ),
      ),
      child: child,
    );
  }

  Widget _buildDistribution(
    BuildContext context,
    LibraryProvider library,
  ) {
    final colors = Theme.of(context).colorScheme;

    final total = library.totalBooks;

    final sections = <PieChartSectionData>[
      if (library.completedCount > 0)
        PieChartSectionData(
          value: library.completedCount.toDouble(),
          color: completedColor,
          radius: 30,
          showTitle: false,
        ),
      if (library.readingCount > 0)
        PieChartSectionData(
          value: library.readingCount.toDouble(),
          color: readingColor,
          radius: 30,
          showTitle: false,
        ),
      if (library.wantToReadCount > 0)
        PieChartSectionData(
          value: library.wantToReadCount.toDouble(),
          color: waitingColor,
          radius: 30,
          showTitle: false,
        ),
      if (total == 0)
        PieChartSectionData(
          value: 1,
          color: colors.surfaceContainerHighest,
          radius: 30,
          showTitle: false,
        ),
    ];

    return _sectionCard(
      context,
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Reading distribution',
            style: GoogleFonts.playfairDisplay(
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'Your books by reading status.',
          ),

          const SizedBox(height: 24),

          SizedBox(
            height: 210,
            child: Stack(
              alignment: Alignment.center,
              children: [
                PieChart(
                  PieChartData(
                    sections: sections,
                    centerSpaceRadius: 62,
                    sectionsSpace:
                        sections.length > 1 ? 4 : 0,
                    startDegreeOffset: -90,
                    pieTouchData: PieTouchData(
                      enabled: false,
                    ),
                  ),
                ),

                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$total',
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Text('Books'),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          _legendItem(
            context,
            completedColor,
            'Completed',
            library.completedCount,
            total,
          ),

          const SizedBox(height: 12),

          _legendItem(
            context,
            readingColor,
            'Reading',
            library.readingCount,
            total,
          ),

          const SizedBox(height: 12),

          _legendItem(
            context,
            waitingColor,
            'Want to read',
            library.wantToReadCount,
            total,
          ),
        ],
      ),
    );
  }

  Widget _legendItem(
    BuildContext context,
    Color color,
    String label,
    int value,
    int total,
  ) {
    final percentage =
        total == 0 ? 0 : (value / total * 100).round();

    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),

        const SizedBox(width: 10),

        Expanded(
          child: Text(label),
        ),

        Text(
          '$value ($percentage%)',
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ],
    );
  }

  Widget _buildOverview(
    BuildContext context,
    LibraryProvider library,
    double completionRate,
  ) {
    final colors = Theme.of(context).colorScheme;

    return _sectionCard(
      context,
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Reading overview',
            style: GoogleFonts.playfairDisplay(
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'See how far you have come.',
          ),

          const SizedBox(height: 30),

          _progressMetric(
            context,
            'Completion rate',
            completionRate,
            completedColor,
            '${library.completedCount} of '
                '${library.totalBooks} books completed',
          ),

          const SizedBox(height: 28),

          _progressMetric(
            context,
            'Average reading progress',
            library.averageProgress / 100,
            AppTheme.gold,
            'Average progress across your library',
          ),

          const SizedBox(height: 28),

          const Divider(),

          const SizedBox(height: 20),

          Row(
            children: [
              const Icon(
                Icons.bookmark_border_rounded,
                color: AppTheme.gold,
                size: 32,
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${library.wantToReadCount} books',
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Text(
                      'Waiting to be discovered',
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          Text(
            'Every page brings you one step closer.',
            style: TextStyle(
              fontStyle: FontStyle.italic,
              color: colors.onSurface.withValues(
                alpha: 0.6,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _progressMetric(
    BuildContext context,
    String label,
    double value,
    Color color,
    String description,
  ) {
    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

            Text(
              '${(value * 100).round()}%',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: colors.primary,
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: value,
            minHeight: 10,
            color: color,
            backgroundColor:
                colors.surfaceContainerHighest,
          ),
        ),

        const SizedBox(height: 10),

        Text(
          description,
          style: TextStyle(
            fontSize: 12,
            color: colors.onSurface.withValues(
              alpha: 0.65,
            ),
          ),
        ),
      ],
    );
  }

  Widget _readingBookCard(
    BuildContext context,
    ReadingEntry entry,
  ) {
    final book = entry.book;
    final colors = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      elevation: 0,
      color: colors.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => BookDetailsScreen(
                book: book,
              ),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  width: 65,
                  height: 95,
                  color: colors.surfaceContainerHighest,
                  child: book.coverUrl != null
                      ? Image.network(
                          book.coverUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) {
                            return const Icon(
                              Icons.auto_stories_outlined,
                            );
                          },
                        )
                      : const Icon(
                          Icons.auto_stories_outlined,
                        ),
                ),
              ),

              const SizedBox(width: 16),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      book.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      book.author,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),

                    const SizedBox(height: 14),

                    ClipRRect(
                      borderRadius:
                          BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: entry.progress / 100,
                        minHeight: 7,
                        color: AppTheme.gold,
                        backgroundColor:
                            colors.surfaceContainerHighest,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Wrap(
                      spacing: 12,
                      runSpacing: 4,
                      children: [
                        Text(
                          '${entry.progress.round()}%',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        if ((book.numberOfPages ?? 0) > 0)
                          Text(
                            '${entry.pagesRead} / '
                            '${book.numberOfPages} pages',
                            style: const TextStyle(
                              fontSize: 12,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 10),

              Icon(
                Icons.chevron_right_rounded,
                color: colors.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyReading(BuildContext context) {
    return _sectionCard(
      context,
      Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const Icon(
                Icons.menu_book_outlined,
                size: 60,
                color: AppTheme.gold,
              ),

              const SizedBox(height: 16),

              Text(
                'No books in progress yet.',
                textAlign: TextAlign.center,
                style: GoogleFonts.playfairDisplay(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'Start reading a book from your library.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMotivation(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppTheme.primary,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.auto_awesome_rounded,
            color: AppTheme.gold,
            size: 32,
          ),

          const SizedBox(height: 16),

          Text(
            'Great stories take time.',
            textAlign: TextAlign.center,
            style: GoogleFonts.playfairDisplay(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),

          const SizedBox(height: 10),

          const Text(
            'Keep reading, keep learning, '
            'and enjoy every chapter.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }
}
