
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import '../models/book.dart';
import '../providers/library_provider.dart';
import '../theme/app_theme.dart';

class BookDetailsScreen extends StatefulWidget {
  final Book book;
  final Object? heroTag;

  const BookDetailsScreen({
    super.key,
    required this.book,
    this.heroTag,
  });

  @override
  State<BookDetailsScreen> createState() =>
      _BookDetailsScreenState();
}

class _BookDetailsScreenState
    extends State<BookDetailsScreen> {
  String? _description;
  List<String> _subjects = [];

  bool _isLoading = true;
  bool _hasError = false;
  double? _draftProgress;

  Book get book => widget.book;

  @override
  void initState() {
    super.initState();
    _subjects = book.subjects;
    _loadBookDetails();
  }

  Future<void> _loadBookDetails() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      final workId = book.id.split('/').last;

      if (workId.isEmpty) {
        throw Exception('Missing book ID');
      }

      final url = Uri.https(
        'openlibrary.org',
        '/works/$workId.json',
      );

      final response = await http
          .get(url)
          .timeout(const Duration(seconds: 20));

      if (response.statusCode != 200) {
        throw Exception('Unable to load details');
      }

      final data = jsonDecode(response.body)
          as Map<String, dynamic>;

      final description = data['description'];

      String? descriptionText;

      if (description is String) {
        descriptionText = description;
      } else if (description is Map) {
        descriptionText =
            description['value']?.toString();
      }

      if (!mounted) return;

      setState(() {
        _description = descriptionText;

        if (data['subjects'] is List) {
          _subjects = (data['subjects'] as List)
              .whereType<String>()
              .take(8)
              .toList();
        }

        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _hasError = true;
      });
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Future<void> _toggleLibrary() async {
    final library = context.read<LibraryProvider>();

    if (library.isLoading) return;

    if (library.isSaved(book.id)) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Remove book?'),
          content: const Text(
            'This will remove the book, reading progress '
            'and notes from your library.',
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, true),
              child: const Text(
                'Remove',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        ),
      );

      if (confirmed != true || !mounted) return;

      await library.removeBook(book.id);

      _showMessage(
        library.storageError ??
            'Book removed from your library',
      );
    } else {
      await library.addBook(book);

      _showMessage(
        library.storageError ??
            'Book added to your library',
      );
    }
  }

  Future<void> _changeStatus(String status) async {
    final library = context.read<LibraryProvider>();

    await library.updateStatus(book.id, status);

    if (library.storageError != null) {
      _showMessage(library.storageError!);
    }
  }

  Future<void> _saveProgress(double value) async {
    final library = context.read<LibraryProvider>();

    final saving = library.updateProgress(
      book.id,
      value,
    );

    setState(() {
      _draftProgress = null;
    });

    await saving;

    if (library.storageError != null) {
      _showMessage(library.storageError!);
    }
  }

  Future<void> _openNoteDialog({
    int? noteIndex,
    String? existingNote,
  }) async {
    final library = context.read<LibraryProvider>();

    String note = existingNote ?? '';

    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          noteIndex == null ? 'Add note' : 'Edit note',
        ),
        content: SizedBox(
          width: 450,
          child: TextFormField(
            initialValue: note,
            autofocus: true,
            minLines: 4,
            maxLines: 8,
            onChanged: (value) => note = value,
            decoration: const InputDecoration(
              hintText: 'Write your thoughts...',
              border: OutlineInputBorder(),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (note.trim().isNotEmpty) {
                Navigator.pop(
                  dialogContext,
                  note.trim(),
                );
              }
            },
            child: const Text('Save note'),
          ),
        ],
      ),
    );

    if (result == null || !mounted) return;

    if (noteIndex == null) {
      await library.addNote(book.id, result);
    } else {
      await library.editNote(
        book.id,
        noteIndex,
        result,
      );
    }

    _showMessage(
      library.storageError ?? 'Note saved',
    );
  }

  Future<void> _deleteNote(int index) async {
    final library = context.read<LibraryProvider>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete note?'),
        content: const Text(
          'This note will be permanently removed.',
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, true),
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    await library.deleteNote(book.id, index);

    _showMessage(
      library.storageError ?? 'Note deleted',
    );
  }

  @override
  Widget build(BuildContext context) {
    final library = context.watch<LibraryProvider>();
    final colors = Theme.of(context).colorScheme;

    final isSaved = library.isSaved(book.id);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Book details'),
        actions: [
          IconButton(
            tooltip: isSaved
                ? 'Remove from library'
                : 'Add to library',
            onPressed: library.isLoading
                ? null
                : _toggleLibrary,
            icon: Icon(
              isSaved
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_border_rounded,
            ),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 1050,
              ),
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  LayoutBuilder(
                    builder: (context, constraints) {
                      if (constraints.maxWidth < 600) {
                        return Column(
                          children: [
                            _buildCover(),
                            const SizedBox(height: 28),
                            _buildBookInfo(),
                          ],
                        );
                      }

                      return Row(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          _buildCover(),
                          const SizedBox(width: 40),
                          Expanded(
                            child: _buildBookInfo(),
                          ),
                        ],
                      );
                    },
                  ),

                  if (library.storageError != null) ...[
                    const SizedBox(height: 16),
                    Text(
                      library.storageError!,
                      style: TextStyle(
                        color: colors.error,
                      ),
                    ),
                  ],

                  const SizedBox(height: 40),

                  Text(
                    'About the book',
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 27,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 16),

                  _buildDescription(),

                  if (_subjects.isNotEmpty) ...[
                    const SizedBox(height: 28),

                    Text(
                      'Categories',
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _subjects.take(8).map(
                        (subject) {
                          return Chip(
                            label: Text(subject),
                            backgroundColor:
                                colors.primary.withValues(
                              alpha: 0.07,
                            ),
                            side: BorderSide.none,
                          );
                        },
                      ).toList(),
                    ),
                  ],

                  const SizedBox(height: 32),
                  const Divider(),
                  const SizedBox(height: 24),

                  _buildReadingSection(),

                  const SizedBox(height: 28),

                  _buildNotesSection(),

                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCover() {
    final colors = Theme.of(context).colorScheme;

    final cover = Container(
      width: 240,
      height: 350,
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.16),
            blurRadius: 25,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: book.largeCoverUrl != null
          ? Image.network(
              book.largeCoverUrl!,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) {
                return const Icon(
                  Icons.auto_stories_rounded,
                  size: 90,
                );
              },
            )
          : const Icon(
              Icons.auto_stories_rounded,
              size: 90,
            ),
    );

    if (widget.heroTag == null) return cover;

    return Hero(
      tag: widget.heroTag!,
      child: cover,
    );
  }

  Widget _buildBookInfo() {
    final colors = Theme.of(context).colorScheme;
    final library = context.watch<LibraryProvider>();

    final isSaved = library.isSaved(book.id);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'DISCOVER YOUR NEXT CHAPTER',
          style: TextStyle(
            color: AppTheme.gold,
            fontSize: 11,
            letterSpacing: 2,
            fontWeight: FontWeight.w600,
          ),
        ),

        const SizedBox(height: 14),

        Text(
          book.title,
          style: GoogleFonts.playfairDisplay(
            fontSize: 36,
            fontWeight: FontWeight.bold,
            height: 1.2,
          ),
        ),

        const SizedBox(height: 12),

        Text(
          'by ${book.author}',
          style: TextStyle(
            fontSize: 17,
            color: colors.onSurface.withValues(
              alpha: 0.65,
            ),
          ),
        ),

        const SizedBox(height: 28),

        Wrap(
          spacing: 14,
          runSpacing: 14,
          children: [
            _infoCard(
              Icons.calendar_today_outlined,
              'Published',
              book.firstPublishYear?.toString() ?? 'N/A',
            ),
            _infoCard(
              Icons.menu_book_outlined,
              'Pages',
              book.numberOfPages?.toString() ?? 'N/A',
            ),
            _infoCard(
              Icons.star_rounded,
              'Rating',
              book.rating != null
                  ? '${book.rating!.toStringAsFixed(1)}/5'
                  : 'N/A',
            ),
          ],
        ),

        const SizedBox(height: 30),

        SizedBox(
          width: double.infinity,
          height: 54,
          child: ElevatedButton.icon(
            onPressed: library.isLoading
                ? null
                : _toggleLibrary,
            icon: Icon(
              isSaved
                  ? Icons.check_circle_outline
                  : Icons.bookmark_add_outlined,
            ),
            label: Text(
              isSaved
                  ? 'Added to my library'
                  : 'Add to my library',
            ),
          ),
        ),

        const SizedBox(height: 10),

        Text(
          isSaved
              ? 'This book is in your personal collection.'
              : 'Save this book to track your reading journey.',
          style: TextStyle(
            fontSize: 12,
            color: colors.onSurface.withValues(
              alpha: 0.55,
            ),
          ),
        ),
      ],
    );
  }

  Widget _infoCard(
    IconData icon,
    String label,
    String value,
  ) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      width: 120,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.primary.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: colors.primary,
            size: 24,
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: colors.onSurface.withValues(
                alpha: 0.6,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDescription() {
    final colors = Theme.of(context).colorScheme;

    if (_isLoading) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_hasError) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Unable to load the book description.',
          ),
          TextButton.icon(
            onPressed: _loadBookDetails,
            icon: const Icon(Icons.refresh),
            label: const Text('Try again'),
          ),
        ],
      );
    }

    return Text(
      _description?.trim().isNotEmpty == true
          ? _description!
          : 'No description available for this book.',
      style: TextStyle(
        fontSize: 15,
        height: 1.8,
        color: colors.onSurface.withValues(alpha: 0.8),
      ),
    );
  }

  Widget _buildReadingSection() {
    final colors = Theme.of(context).colorScheme;
    final library = context.watch<LibraryProvider>();

    final entry = library.getEntry(book.id);

    final isSaved = entry != null;
    final status = entry?.status ?? 'Want to read';
    final progress = _draftProgress ??
        entry?.progress ??
        0.0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: colors.primary.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Your reading journey',
            style: GoogleFonts.playfairDisplay(
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 20),

          if (!isSaved) ...[
            const Text(
              'Add this book to your library to track '
              'your reading progress.',
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: library.isLoading
                  ? null
                  : _toggleLibrary,
              icon: const Icon(Icons.bookmark_add_outlined),
              label: const Text('Add to my library'),
            ),
          ] else ...[
            const Text(
              'Reading status',
              style: TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 12),

            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                'Want to read',
                'Reading',
                'Completed',
              ].map((item) {
                return ChoiceChip(
                  label: Text(item),
                  selected: status == item,
                  onSelected: (selected) {
                    if (selected) {
                      _changeStatus(item);
                    }
                  },
                );
              }).toList(),
            ),

            const SizedBox(height: 28),

            Row(
              mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Reading progress',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '${progress.round()}%',
                  style: TextStyle(
                    color: colors.primary,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            Slider(
              value: progress,
              min: 0,
              max: 100,
              divisions: 100,
              activeColor: AppTheme.gold,
              label: '${progress.round()}%',
              onChanged: (value) {
                setState(() {
                  _draftProgress = value;
                });
              },
              onChangeEnd: _saveProgress,
            ),

            if (book.numberOfPages != null &&
                book.numberOfPages! > 0)
              Text(
                '${(book.numberOfPages! * progress / 100).round()}'
                ' of ${book.numberOfPages} pages read',
                style: TextStyle(
                  color: colors.onSurface.withValues(
                    alpha: 0.65,
                  ),
                ),
              ),

            const SizedBox(height: 12),

            const Text(
              'One page at a time.',
              style: TextStyle(
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildNotesSection() {
    final library = context.watch<LibraryProvider>();
    final colors = Theme.of(context).colorScheme;

    final entry = library.getEntry(book.id);

    if (entry == null) {
      return const SizedBox.shrink();
    }

    final notes = entry.notes;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: colors.primary.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 20,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'My reading notes',
                style: GoogleFonts.playfairDisplay(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),
              OutlinedButton.icon(
                onPressed: () => _openNoteDialog(),
                icon: const Icon(Icons.add),
                label: const Text('Add note'),
              ),
            ],
          ),

          const SizedBox(height: 20),

          if (notes.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  children: [
                    Icon(
                      Icons.edit_note_rounded,
                      size: 60,
                      color: AppTheme.gold,
                    ),
                    SizedBox(height: 12),
                    Text('No notes yet.'),
                    SizedBox(height: 6),
                    Text(
                      'Save your favorite quotes and thoughts.',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),

          ...List.generate(notes.length, (index) {
            return Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.format_quote_rounded,
                    color: AppTheme.gold,
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: Text(
                      notes[index],
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.6,
                      ),
                    ),
                  ),

                  PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'Edit') {
                        _openNoteDialog(
                          noteIndex: index,
                          existingNote: notes[index],
                        );
                      } else {
                        _deleteNote(index);
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                        value: 'Edit',
                        child: Text('Edit note'),
                      ),
                      PopupMenuItem(
                        value: 'Delete',
                        child: Text(
                          'Delete note',
                          style: TextStyle(
                            color: Colors.red,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
