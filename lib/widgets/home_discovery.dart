
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../models/book.dart';
import '../models/reading_entry.dart';
import '../providers/library_provider.dart';
import '../services/book_api.dart';
import '../theme/app_theme.dart';
import '../screens/book_details_screen.dart';
import '../screens/search_screen.dart';
import 'book_card.dart';

class HomeDiscovery extends StatefulWidget {
  const HomeDiscovery({super.key});

  @override
  State<HomeDiscovery> createState() => _HomeDiscoveryState();
}

class _HomeDiscoveryState extends State<HomeDiscovery> {
  late Future<List<Book>> _featuredFuture;

  Future<List<Book>>? _recommendedFuture;

  String? _recommendationKey;
  String _recommendationLabel = 'Discover something new';

  static const _categories = [
    ('Fiction', 'fiction', Icons.auto_stories_outlined),
    ('Fantasy', 'fantasy', Icons.auto_awesome_outlined),
    ('Science', 'science', Icons.science_outlined),
    ('History', 'history', Icons.history_edu_outlined),
    ('Romance', 'romance', Icons.favorite_border),
    ('Mystery', 'mystery', Icons.search_rounded),
    ('Biography', 'biography', Icons.person_outline),
    ('Self-help', 'self-help', Icons.psychology_outlined),
  ];

  @override
  void initState() {
    super.initState();
    _featuredFuture = BookApi.getFeaturedBooks();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateRecommendations(context.watch<LibraryProvider>());
  }

  List<ReadingEntry> _libraryEntries(LibraryProvider library) {
    return [
      ...library.filterByStatus('Reading'),
      ...library.filterByStatus('Completed'),
      ...library.filterByStatus('Want to read'),
    ];
  }

  void _updateRecommendations(LibraryProvider library) {
    final entries = _libraryEntries(library);
    final subjectCounts = <String, int>{};

    for (final entry in entries) {
      final subjects = entry.book.subjects
          .map((subject) => subject.trim().toLowerCase())
          .where((subject) => subject.isNotEmpty)
          .toSet();

      for (final subject in subjects) {
        subjectCounts[subject] =
            (subjectCounts[subject] ?? 0) + 1;
      }
    }

    final rankedSubjects = subjectCounts.entries.toList()
      ..sort((a, b) {
        final comparison = b.value.compareTo(a.value);
        return comparison != 0
            ? comparison
            : a.key.compareTo(b.key);
      });

    String query;
    String label;

    if (rankedSubjects.isNotEmpty) {
      final subject = rankedSubjects.first.key;
      final safeSubject = subject.replaceAll('"', '');

      query = 'subject:"$safeSubject"';
      label = 'Based on your interest in $subject';
    } else if (entries.isNotEmpty &&
        entries.first.book.author.trim().isNotEmpty &&
        entries.first.book.author.toLowerCase() !=
            'unknown author') {
      final author = entries.first.book.author;
      final safeAuthor = author.replaceAll('"', '');

      query = 'author:"$safeAuthor"';
      label = 'More books by $author';
    } else {
      query = 'subject:classics';
      label = 'Discover something new';
    }

    if (_recommendationKey == query &&
        _recommendedFuture != null) {
      return;
    }

    _recommendationKey = query;
    _recommendationLabel = label;
    _recommendedFuture = BookApi.searchBooks(query);
  }

  void _openBook(Book book) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BookDetailsScreen(book: book),
      ),
    );
  }

  void _openCategory(String name, String subject) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(title: Text(name)),
          body: SearchScreen(
            initialQuery: 'subject:$subject',
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final library = context.watch<LibraryProvider>();

    final readingBooks = library.filterByStatus('Reading');

    final savedIds = _libraryEntries(library)
        .map((entry) => entry.book.id)
        .toSet();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (readingBooks.isNotEmpty) ...[
          _sectionHeading(
            'Continue reading',
            'Pick up where you left off.',
          ),
          const SizedBox(height: 18),
          ...readingBooks.take(3).map(
                (entry) => _continueReadingCard(entry),
              ),
          const SizedBox(height: 32),
        ],

        _sectionHeading(
          'Featured books',
          'Find inspiration for your next chapter.',
          action: () => _openCategory(
            'Featured books',
            'fiction',
          ),
        ),

        const SizedBox(height: 18),

        _buildBookSection(
          future: _featuredFuture,
          onRetry: () {
            setState(() {
              _featuredFuture = BookApi.getFeaturedBooks();
            });
          },
        ),

        const SizedBox(height: 36),

        _sectionHeading(
          'Browse categories',
          'Explore the stories that interest you.',
        ),

        const SizedBox(height: 18),

        _buildCategories(),

        const SizedBox(height: 36),

        _sectionHeading(
          'Recommended for you',
          _recommendationLabel,
        ),

        const SizedBox(height: 18),

        _buildBookSection(
          future: _recommendedFuture,
          excludedIds: savedIds,
          onRetry: () {
            setState(() {
              _recommendedFuture = BookApi.searchBooks(
                _recommendationKey ?? 'subject:classics',
              );
            });
          },
        ),

        const SizedBox(height: 32),

        _buildFooter(),

        const SizedBox(height: 24),
      ],
    );
  }

  Widget _sectionHeading(
    String title,
    String subtitle, {
    VoidCallback? action,
  }) {
    final colors = Theme.of(context).colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.playfairDisplay(
                  fontSize: 27,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 13,
                  color: colors.onSurface.withValues(
                    alpha: 0.65,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (action != null)
          TextButton(
            onPressed: action,
            child: const Text('See all'),
          ),
      ],
    );
  }

  Widget _buildBookSection({
    required Future<List<Book>>? future,
    required VoidCallback onRetry,
    Set<String> excludedIds = const {},
  }) {
    final colors = Theme.of(context).colorScheme;

    return FutureBuilder<List<Book>>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState ==
            ConnectionState.waiting) {
          return const _BookLoadingSkeleton();
        }

        if (snapshot.hasError) {
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: colors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.wifi_off_rounded,
                  size: 38,
                  color: AppTheme.gold,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Unable to load books.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                TextButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Try again'),
                ),
              ],
            ),
          );
        }

        final seenIds = <String>{};

        final books = (snapshot.data ?? <Book>[])
            .where(
              (book) =>
                  !excludedIds.contains(book.id) &&
                  seenIds.add(book.id),
            )
            .take(10)
            .toList();

        if (books.isEmpty) {
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            child: const Text(
              'No new books found in this collection.',
              textAlign: TextAlign.center,
            ),
          );
        }

        return _HorizontalBookShelf(
          books: books,
          onBookTap: _openBook,
        );
      },
    );
  }

  Widget _buildCategories() {
    final colors = Theme.of(context).colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 1100
            ? 8
            : constraints.maxWidth >= 800
                ? 4
                : constraints.maxWidth >= 550
                    ? 3
                    : 2;

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _categories.length,
          gridDelegate:
              SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            mainAxisExtent: 108,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
          ),
          itemBuilder: (context, index) {
            final category = _categories[index];

            return Material(
              color: colors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(18),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                mouseCursor: SystemMouseCursors.click,
                hoverColor: AppTheme.gold.withValues(
                  alpha: 0.12,
                ),
                onTap: () {
                  _openCategory(
                    category.$1,
                    category.$2,
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        category.$3,
                        color: AppTheme.gold,
                        size: 30,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        category.$1,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _continueReadingCard(ReadingEntry entry) {
    final book = entry.book;
    final colors = Theme.of(context).colorScheme;

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      color: colors.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        mouseCursor: SystemMouseCursors.click,
        onTap: () => _openBook(book),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  width: 70,
                  height: 105,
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
                  crossAxisAlignment: CrossAxisAlignment.start,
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

                    const SizedBox(height: 6),

                    Text(
                      book.author,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),

                    const SizedBox(height: 14),

                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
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
                      spacing: 10,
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
                            '${entry.pagesRead} of '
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

  Widget _buildFooter() {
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
            Icons.auto_stories_rounded,
            color: AppTheme.gold,
            size: 36,
          ),
          const SizedBox(height: 16),
          Text(
            'Your next chapter awaits.',
            textAlign: TextAlign.center,
            style: GoogleFonts.playfairDisplay(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Discover new worlds, one book at a time.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white70),
          ),
        ],
      ),
    );
  }
}

// Responsive horizontal book shelf

class _HorizontalBookShelf extends StatefulWidget {
  final List<Book> books;
  final ValueChanged<Book> onBookTap;

  const _HorizontalBookShelf({
    required this.books,
    required this.onBookTap,
  });

  @override
  State<_HorizontalBookShelf> createState() =>
      _HorizontalBookShelfState();
}

class _HorizontalBookShelfState
    extends State<_HorizontalBookShelf> {
  final ScrollController _controller = ScrollController();

  bool _canGoBack = false;
  bool _canGoForward = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_updateButtons);
  }

  void _updateButtons() {
    if (!mounted || !_controller.hasClients) return;

    final position = _controller.position;

    if (!position.hasContentDimensions) return;

    final canGoBack = position.pixels > 1;

    final canGoForward =
        position.pixels < position.maxScrollExtent - 1;

    if (canGoBack != _canGoBack ||
        canGoForward != _canGoForward) {
      setState(() {
        _canGoBack = canGoBack;
        _canGoForward = canGoForward;
      });
    }
  }

  void _scroll(bool forward) {
    if (!_controller.hasClients) return;

    final position = _controller.position;
    final distance = position.viewportDimension * 0.75;

    final target = (
      position.pixels + (forward ? distance : -distance)
    ).clamp(
      0.0,
      position.maxScrollExtent,
    ).toDouble();

    _controller.animateTo(
      target,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void dispose() {
    _controller.removeListener(_updateButtons);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 650;

        WidgetsBinding.instance.addPostFrameCallback((_) {
          _updateButtons();
        });

        return Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (isDesktop) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  _arrowButton(
                    icon: Icons.chevron_left_rounded,
                    tooltip: 'Previous books',
                    enabled: _canGoBack,
                    onPressed: () => _scroll(false),
                  ),
                  const SizedBox(width: 8),
                  _arrowButton(
                    icon: Icons.chevron_right_rounded,
                    tooltip: 'Next books',
                    enabled: _canGoForward,
                    onPressed: () => _scroll(true),
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],

            SizedBox(
              height: 326,
              child: ScrollConfiguration(
                behavior: ScrollConfiguration.of(context)
                    .copyWith(
                  scrollbars: false,
                  dragDevices: {
                    PointerDeviceKind.touch,
                    PointerDeviceKind.mouse,
                    PointerDeviceKind.trackpad,
                    PointerDeviceKind.stylus,
                  },
                ),
                child: Scrollbar(
                  controller: _controller,
                  thumbVisibility: isDesktop,
                  interactive: isDesktop,
                  radius: const Radius.circular(10),
                  thickness: 6,
                  child: ListView.separated(
                    controller: _controller,
                    primary: false,
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.only(bottom: 16),
                    itemCount: widget.books.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(width: 16),
                    itemBuilder: (context, index) {
                      final book = widget.books[index];

                      return SizedBox(
                        width: 170,
                        child: BookCard(
                          book: book,
                          onTap: () => widget.onBookTap(book),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),

            if (isDesktop && (_canGoBack || _canGoForward))
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  'Drag or use the arrows to explore',
                  style: TextStyle(
                    fontSize: 11,
                    color: colors.onSurface.withValues(
                      alpha: 0.45,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _arrowButton({
    required IconData icon,
    required String tooltip,
    required bool enabled,
    required VoidCallback onPressed,
  }) {
    final colors = Theme.of(context).colorScheme;

    return IconButton(
      tooltip: tooltip,
      onPressed: enabled ? onPressed : null,
      style: IconButton.styleFrom(
        backgroundColor: colors.surfaceContainerLow,
        foregroundColor: colors.primary,
        disabledForegroundColor:
            colors.onSurface.withValues(alpha: 0.25),
        side: BorderSide(
          color: colors.onSurface.withValues(alpha: 0.10),
        ),
        minimumSize: const Size(42, 42),
      ),
      icon: Icon(icon),
    );
  }
}

// Animated loading skeleton

class _BookLoadingSkeleton extends StatefulWidget {
  const _BookLoadingSkeleton();

  @override
  State<_BookLoadingSkeleton> createState() =>
      _BookLoadingSkeletonState();
}

class _BookLoadingSkeletonState
    extends State<_BookLoadingSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animation;

  @override
  void initState() {
    super.initState();

    _animation = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        final color = Color.lerp(
          colors.surfaceContainerLow,
          colors.surfaceContainerHighest,
          _animation.value,
        )!;

        return SizedBox(
          height: 310,
          child: ListView.separated(
            primary: false,
            physics: const NeverScrollableScrollPhysics(),
            scrollDirection: Axis.horizontal,
            itemCount: 8,
            separatorBuilder: (_, _) =>
                const SizedBox(width: 16),
            itemBuilder: (context, index) {
              return SizedBox(
                width: 170,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _placeholder(
                      width: 150,
                      height: 210,
                      color: color,
                      radius: 16,
                    ),
                    const SizedBox(height: 12),
                    _placeholder(
                      width: 140,
                      height: 14,
                      color: color,
                    ),
                    const SizedBox(height: 8),
                    _placeholder(
                      width: 110,
                      height: 14,
                      color: color,
                    ),
                    const SizedBox(height: 8),
                    _placeholder(
                      width: 90,
                      height: 10,
                      color: color,
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _placeholder({
    required double width,
    required double height,
    required Color color,
    double radius = 6,
  }) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}
