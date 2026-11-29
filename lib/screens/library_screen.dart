
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../models/reading_entry.dart';
import '../providers/library_provider.dart';
import '../theme/app_theme.dart';
import 'book_details_screen.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() =>
      _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  String _selectedFilter = 'All';

  final List<String> _filters = [
    'All',
    'Want to read',
    'Reading',
    'Completed',
  ];

  @override
  Widget build(BuildContext context) {
    final library = context.watch<LibraryProvider>();
    final colors = Theme.of(context).colorScheme;

    final books = library.filterByStatus(_selectedFilter);

    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 600;

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 1100,
              ),
              child: CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(
                      compact ? 16 : 24,
                      compact ? 16 : 24,
                      compact ? 16 : 24,
                      16,
                    ),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'YOUR PERSONAL COLLECTION',
                            style: TextStyle(
                              color: AppTheme.gold,
                              fontSize: 11,
                              letterSpacing: 2,
                              fontWeight: FontWeight.w600,
                            ),
                          ),

                          const SizedBox(height: 10),

                          Text(
                            'My Library',
                            style: GoogleFonts.playfairDisplay(
                              fontSize: compact ? 30 : 36,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 8),

                          const Text(
                            'Every book is a part of your story.',
                          ),

                          SizedBox(
                            height: compact ? 20 : 24,
                          ),

                          Row(
                            children: [
                              Expanded(
                                child: _statCard(
                                  'Total books',
                                  library.totalBooks,
                                  Icons.auto_stories_outlined,
                                  compact,
                                ),
                              ),

                              SizedBox(
                                width: compact ? 8 : 12,
                              ),

                              Expanded(
                                child: _statCard(
                                  'Reading',
                                  library.readingCount,
                                  Icons.menu_book_outlined,
                                  compact,
                                ),
                              ),

                              SizedBox(
                                width: compact ? 8 : 12,
                              ),

                              Expanded(
                                child: _statCard(
                                  'Completed',
                                  library.completedCount,
                                  Icons.check_circle_outline,
                                  compact,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 24),

                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: _filters.map((filter) {
                              return ChoiceChip(
                                label: Text(
                                  filter == 'All'
                                      ? 'All Books'
                                      : filter,
                                ),
                                selected:
                                    _selectedFilter == filter,
                                onSelected: (_) {
                                  setState(() {
                                    _selectedFilter = filter;
                                  });
                                },
                              );
                            }).toList(),
                          ),

                          if (library.storageError != null)
                            Padding(
                              padding: const EdgeInsets.only(
                                top: 16,
                              ),
                              child: Text(
                                library.storageError!,
                                style: TextStyle(
                                  color: colors.error,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),

                  if (library.isLoading)
                    const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.all(40),
                        child: Center(
                          child: CircularProgressIndicator(),
                        ),
                      ),
                    )

                  else if (books.isEmpty)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 32,
                        ),
                        child: _emptyLibrary(compact),
                      ),
                    )

                  else
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(
                        compact ? 16 : 24,
                        0,
                        compact ? 16 : 24,
                        24,
                      ),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            return Padding(
                              padding: const EdgeInsets.only(
                                bottom: 14,
                              ),
                              child: _bookTile(
                                books[index],
                                compact,
                              ),
                            );
                          },
                          childCount: books.length,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _statCard(
    String label,
    int value,
    IconData icon,
    bool compact,
  ) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 6 : 12,
        vertical: compact ? 14 : 20,
      ),
      decoration: BoxDecoration(
        color: AppTheme.primary,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: AppTheme.gold,
            size: compact ? 22 : 26,
          ),

          const SizedBox(height: 10),

          Text(
            '$value',
            style: GoogleFonts.playfairDisplay(
              color: Colors.white,
              fontSize: compact ? 25 : 30,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white70,
              fontSize: compact ? 10 : 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyLibrary(bool compact) {
    final colors = Theme.of(context).colorScheme;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.bookmarks_outlined,
            size: compact ? 58 : 75,
            color: AppTheme.gold,
          ),

          const SizedBox(height: 16),

          Text(
            _selectedFilter == 'All'
                ? 'Your library is waiting.'
                : 'No books in this category.',
            textAlign: TextAlign.center,
            style: GoogleFonts.playfairDisplay(
              fontSize: compact ? 21 : 23,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          Text(
            _selectedFilter == 'All'
                ? 'Explore books and save your favorites.'
                : 'Books with this reading status will appear here.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colors.onSurface.withValues(
                alpha: 0.65,
              ),
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _bookTile(
    ReadingEntry entry,
    bool compact,
  ) {
    final book = entry.book;
    final colors = Theme.of(context).colorScheme;

    return Card(
      margin: EdgeInsets.zero,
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
          padding: EdgeInsets.all(
            compact ? 12 : 16,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  width: compact ? 60 : 85,
                  height: compact ? 90 : 128,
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

              SizedBox(
                width: compact ? 12 : 18,
              ),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      book.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: compact ? 15 : 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      book.author,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: compact ? 12 : 14,
                        color: colors.onSurface.withValues(
                          alpha: 0.7,
                        ),
                      ),
                    ),

                    const SizedBox(height: 10),

                    Text(
                      entry.status,
                      style: const TextStyle(
                        color: AppTheme.gold,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),

                    const SizedBox(height: 10),

                    ClipRRect(
                      borderRadius:
                          BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: (entry.progress / 100)
                            .clamp(0.0, 1.0)
                            .toDouble(),
                        minHeight: 6,
                        color: AppTheme.gold,
                        backgroundColor:
                            colors.surfaceContainerHighest,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      '${entry.progress.round()}% completed',
                      style: const TextStyle(
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),

              PopupMenuButton<String>(
                tooltip: 'Book options',
                onSelected: (value) async {
                  if (value == 'Remove') {
                    await _confirmRemove(entry);
                  } else {
                    await context
                        .read<LibraryProvider>()
                        .updateStatus(book.id, value);
                  }
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(
                    value: 'Want to read',
                    child: Text('Want to read'),
                  ),

                  PopupMenuItem(
                    value: 'Reading',
                    child: Text('Reading'),
                  ),

                  PopupMenuItem(
                    value: 'Completed',
                    child: Text('Completed'),
                  ),

                  PopupMenuDivider(),

                  PopupMenuItem(
                    value: 'Remove',
                    child: Text(
                      'Remove from library',
                      style: TextStyle(
                        color: Colors.red,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmRemove(
    ReadingEntry entry,
  ) async {
    final library = context.read<LibraryProvider>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Remove book?'),

        content: Text(
          'Remove "${entry.book.title}" and its reading data '
          'from your library?',
        ),

        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, false);
            },
            child: const Text('Cancel'),
          ),

          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, true);
            },
            child: const Text(
              'Remove',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await library.removeBook(entry.book.id);
    }
  }
}
