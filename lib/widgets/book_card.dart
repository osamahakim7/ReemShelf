
import 'package:flutter/material.dart';

import '../models/book.dart';
import '../screens/book_details_screen.dart';

class BookCard extends StatefulWidget {
  final Book book;
  final VoidCallback? onTap;

  const BookCard({
    super.key,
    required this.book,
    this.onTap,
  });

  @override
  State<BookCard> createState() => _BookCardState();
}

class _BookCardState extends State<BookCard> {
  bool _isHovered = false;

  final Object _heroTag = Object();

  Book get book => widget.book;

  void _openBook() {
    if (widget.onTap != null) {
      widget.onTap!();
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BookDetailsScreen(
          book: book,
          heroTag: _heroTag,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) {
        setState(() => _isHovered = true);
      },
      onExit: (_) {
        setState(() => _isHovered = false);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        transform: Matrix4.translationValues(
          0,
          _isHovered ? -3 : 0,
          0,
        ),
        child: SizedBox(
          width: 170,
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: _openBook,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final availableWidth =
                      constraints.maxWidth.isFinite
                          ? constraints.maxWidth
                          : 170.0;

                  final coverWidth =
                      availableWidth.clamp(0.0, 170.0).toDouble();

                  final maxCoverHeight =
                      constraints.maxHeight.isFinite
                          ? (constraints.maxHeight - 90)
                              .clamp(0.0, 230.0)
                              .toDouble()
                          : 230.0;

                  final coverHeight = (coverWidth * 1.4)
                      .clamp(0.0, maxCoverHeight)
                      .toDouble();

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Hero(
                        tag: _heroTag,
                        child: AnimatedContainer(
                          duration:
                              const Duration(milliseconds: 180),
                          width: coverWidth,
                          height: coverHeight,
                          decoration: BoxDecoration(
                            color: colors.primary.withValues(
                              alpha: 0.08,
                            ),
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(
                                  alpha: _isHovered ? 0.18 : 0.07,
                                ),
                                blurRadius: _isHovered ? 16 : 8,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: book.coverUrl != null
                              ? Image.network(
                                  book.coverUrl!,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) =>
                                      _placeholder(),
                                  loadingBuilder:
                                      (context, child, progress) {
                                    if (progress == null) {
                                      return child;
                                    }

                                    return const Center(
                                      child: SizedBox(
                                        width: 24,
                                        height: 24,
                                        child:
                                            CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      ),
                                    );
                                  },
                                )
                              : _placeholder(),
                        ),
                      ),

                      const SizedBox(height: 12),

                      Text(
                        book.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      const SizedBox(height: 4),

                      Text(
                        book.author,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: colors.onSurface.withValues(
                            alpha: 0.6,
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _placeholder() {
    return const Center(
      child: Icon(
        Icons.menu_book_rounded,
        size: 50,
      ),
    );
  }
}
