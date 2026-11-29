
import 'package:flutter/material.dart';

import '../models/book.dart';
import '../services/book_api.dart';
import '../widgets/book_card.dart';
import '../widgets/loading_widget.dart';
import 'book_details_screen.dart';

class SearchScreen extends StatefulWidget {
  final String? initialQuery;

  const SearchScreen({
    super.key,
    this.initialQuery,
  });

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController =
      TextEditingController();

  List<Book> _books = [];
  bool _isLoading = false;
  bool _hasSearched = false;
  String? _errorMessage;
  int _requestId = 0;

  @override
  void initState() {
    super.initState();

    if (widget.initialQuery != null) {
      _searchController.text = widget.initialQuery!;

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _searchBooks(widget.initialQuery!);
        }
      });
    }
  }

  Future<void> _searchBooks(String query) async {
    if (query.trim().isEmpty) return;

    final requestId = ++_requestId;

    FocusScope.of(context).unfocus();

    setState(() {
      _isLoading = true;
      _hasSearched = true;
      _errorMessage = null;
      _books = [];
    });

    try {
      final books = await BookApi.searchBooks(query);

      if (!mounted || requestId != _requestId) return;

      setState(() {
        _books = books;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted || requestId != _requestId) return;

      setState(() {
        _isLoading = false;
        _errorMessage =
            'Unable to load books. Please try again.';
      });
    }
  }

  void _clearSearch() {
    _requestId++;
    _searchController.clear();

    setState(() {
      _books = [];
      _hasSearched = false;
      _isLoading = false;
      _errorMessage = null;
    });
  }

  void _openBook(Book book) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BookDetailsScreen(book: book),
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 1200,
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'EXPLORE THE WORLD OF BOOKS',
                    style: TextStyle(
                      fontSize: 11,
                      letterSpacing: 2,
                      fontWeight: FontWeight.w600,
                      color: colors.primary,
                    ),
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'Discover your next read.',
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 24),

                  TextField(
                    controller: _searchController,
                    textInputAction: TextInputAction.search,
                    onSubmitted: _searchBooks,
                    decoration: InputDecoration(
                      hintText: 'Search books, authors...',
                      fillColor: colors.surfaceContainerHighest,
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: IconButton(
                        onPressed: _clearSearch,
                        icon: const Icon(Icons.close),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        _searchBooks(_searchController.text);
                      },
                      icon: const Icon(Icons.search),
                      label: const Text('Search books'),
                    ),
                  ),

                  const SizedBox(height: 24),

                  if (!_isLoading &&
                      _errorMessage == null &&
                      _books.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Text(
                        '${_books.length} books found',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),

                  Expanded(
                    child: _buildContent(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const LoadingWidget();
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.wifi_off_rounded,
              size: 60,
            ),

            const SizedBox(height: 16),

            Text(
              _errorMessage!,
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 16),

            ElevatedButton(
              onPressed: () {
                _searchBooks(_searchController.text);
              },
              child: const Text('Try again'),
            ),
          ],
        ),
      );
    }

    if (!_hasSearched) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.auto_stories_outlined, size: 75),

            SizedBox(height: 16),

            Text(
              'Every book is a new adventure.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),

            SizedBox(height: 8),

            Text(
              'Search for a book or your favorite author.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    if (_books.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off_rounded, size: 65),

            SizedBox(height: 16),

            Text('No books found.'),

            SizedBox(height: 8),

            Text('Try searching for something else.'),
          ],
        ),
      );
    }

    return GridView.builder(
      itemCount: _books.length,
      gridDelegate:
          const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 190,
        mainAxisExtent: 310,
        crossAxisSpacing: 16,
        mainAxisSpacing: 20,
      ),
      itemBuilder: (context, index) {
        final book = _books[index];

        return BookCard(
          book: book,
          onTap: () => _openBook(book),
        );
      },
    );
  }
}
