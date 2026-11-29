
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../theme/app_theme.dart';
import '../providers/library_provider.dart';
import '../widgets/home_discovery.dart';

import 'search_screen.dart';
import 'library_screen.dart';
import 'progress_screen.dart';
import 'about_screen.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback onThemeToggle;
  final bool isDarkMode;

  const HomeScreen({
    super.key,
    required this.onThemeToggle,
    required this.isDarkMode,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedIndex = 0;

  void selectPage(int index) {
    setState(() {
      selectedIndex = index;
    });
  }

  void openExplore() => selectPage(1);

  void openAbout() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const AboutScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    final isMobile = width < 600;
    final isDesktop = width >= 1024;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: isMobile ? 12 : 16,
        title: Row(
          children: [
            Icon(
              Icons.auto_stories_rounded,
              size: isMobile ? 26 : 30,
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                'ReemShelf',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.playfairDisplay(
                  fontSize: isMobile ? 24 : 30,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'About ReemShelf',
            onPressed: openAbout,
            icon: const Icon(
              Icons.info_outline_rounded,
            ),
          ),
          IconButton(
            tooltip: widget.isDarkMode
                ? 'Light mode'
                : 'Dark mode',
            onPressed: widget.onThemeToggle,
            icon: Icon(
              widget.isDarkMode
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
            ),
          ),
          SizedBox(width: isMobile ? 4 : 12),
        ],
      ),

      body: Row(
        children: [
          if (!isMobile) ...[
            NavigationRail(
              extended: isDesktop,
              minWidth: 76,
              minExtendedWidth: 220,
              selectedIndex: selectedIndex,
              onDestinationSelected: selectPage,
              labelType: isDesktop
                  ? NavigationRailLabelType.none
                  : NavigationRailLabelType.all,
              groupAlignment: -0.9,
              destinations: const [
                NavigationRailDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home_rounded),
                  label: Text('Home'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.search_rounded),
                  label: Text('Explore'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.bookmarks_outlined),
                  selectedIcon: Icon(Icons.bookmarks_rounded),
                  label: Text('Library'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.bar_chart_rounded),
                  label: Text('Progress'),
                ),
              ],
            ),
            const VerticalDivider(
              thickness: 1,
              width: 1,
            ),
          ],

          Expanded(
            child: IndexedStack(
              index: selectedIndex,
              children: [
                buildHome(),
                const SearchScreen(),
                const LibraryScreen(),
                const ProgressScreen(),
              ],
            ),
          ),
        ],
      ),

      bottomNavigationBar: isMobile
          ? NavigationBar(
              selectedIndex: selectedIndex,
              onDestinationSelected: selectPage,
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home_rounded),
                  label: 'Home',
                ),
                NavigationDestination(
                  icon: Icon(Icons.search_rounded),
                  label: 'Explore',
                ),
                NavigationDestination(
                  icon: Icon(Icons.bookmarks_outlined),
                  selectedIcon: Icon(Icons.bookmarks_rounded),
                  label: 'Library',
                ),
                NavigationDestination(
                  icon: Icon(Icons.bar_chart_rounded),
                  label: 'Progress',
                ),
              ],
            )
          : null,
    );
  }

  Widget buildHome() {
    final library = context.watch<LibraryProvider>();

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 600;
        final wide = constraints.maxWidth >= 1000;

        return SingleChildScrollView(
          padding: EdgeInsets.all(
            compact ? 16 : 32,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 1400,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (wide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: buildIntroduction(false),
                        ),
                        const SizedBox(width: 32),
                        Expanded(
                          child: buildJourneyCard(library, false),
                        ),
                      ],
                    )
                  else ...[
                    buildIntroduction(compact),
                    const SizedBox(height: 28),
                    buildJourneyCard(library, compact),
                  ],

                  const SizedBox(height: 36),

                  const HomeDiscovery(),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget buildIntroduction(bool compact) {
    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'YOUR NEXT CHAPTER STARTS HERE',
          style: TextStyle(
            color: AppTheme.gold,
            fontSize: 11,
            letterSpacing: 2,
            fontWeight: FontWeight.w600,
          ),
        ),

        const SizedBox(height: 14),

        Text(
          'Find your next\nfavorite book.',
          style: GoogleFonts.playfairDisplay(
            fontSize: compact ? 32 : 46,
            fontWeight: FontWeight.bold,
            height: 1.2,
          ),
        ),

        const SizedBox(height: 16),

        Text(
          'Explore stories, discover new worlds, '
          'and build your personal library.',
          style: TextStyle(
            fontSize: compact ? 14 : 16,
            height: 1.6,
            color: colors.onSurface.withValues(alpha: 0.65),
          ),
        ),

        const SizedBox(height: 24),

        TextField(
          readOnly: true,
          onTap: openExplore,
          decoration: const InputDecoration(
            hintText: 'Search books, authors...',
            prefixIcon: Icon(Icons.search),
          ),
        ),
      ],
    );
  }

  Widget buildJourneyCard(
    LibraryProvider library,
    bool compact,
  ) {
    final completedCount = library.completedCount;
    final pagesRead = library.totalPagesRead;

    final completedLabel =
        completedCount == 1 ? 'book' : 'books';

    final pagesLabel =
        pagesRead == 1 ? 'page' : 'pages';

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(compact ? 20 : 28),
      decoration: BoxDecoration(
        color: AppTheme.primary,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.menu_book_rounded,
            color: AppTheme.gold,
            size: 36,
          ),

          const SizedBox(height: 20),

          const Text(
            'YOUR READING JOURNEY',
            style: TextStyle(
              color: AppTheme.gold,
              fontSize: 11,
              letterSpacing: 2,
            ),
          ),

          const SizedBox(height: 10),

          Text(
            'One page at a time.',
            style: GoogleFonts.playfairDisplay(
              color: Colors.white,
              fontSize: compact ? 26 : 30,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          Text(
            library.totalBooks == 0
                ? 'Every great journey begins with a single page.'
                : '$completedCount $completedLabel completed • '
                    '$pagesRead $pagesLabel read',
            style: const TextStyle(
              color: Colors.white70,
            ),
          ),

          const SizedBox(height: 24),

          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: (library.averageProgress / 100)
                  .clamp(0.0, 1.0)
                  .toDouble(),
              minHeight: 7,
              backgroundColor: Colors.white24,
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppTheme.gold,
              ),
            ),
          ),

          const SizedBox(height: 10),

          Text(
            library.totalBooks == 0
                ? 'Start your reading journey'
                : '${library.averageProgress.round()}% '
                    'average reading progress',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
            ),
          ),

          const SizedBox(height: 20),

          Wrap(
            spacing: 12,
            runSpacing: 10,
            children: [
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(
                    color: AppTheme.gold,
                  ),
                ),
                onPressed: () => selectPage(2),
                icon: const Icon(
                  Icons.bookmarks_outlined,
                  size: 18,
                ),
                label: const Text('View my library'),
              ),

              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.gold,
                  foregroundColor: AppTheme.primary,
                ),
                onPressed: () => selectPage(3),
                icon: const Icon(
                  Icons.bar_chart_rounded,
                  size: 18,
                ),
                label: const Text('View progress'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
