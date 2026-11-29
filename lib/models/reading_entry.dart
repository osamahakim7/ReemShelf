
import 'book.dart';

class ReadingEntry {
  final Book book;
  final String status;
  final double progress;
  final List<String> notes;
  final DateTime dateAdded;

  const ReadingEntry({
    required this.book,
    required this.dateAdded,
    this.status = 'Want to read',
    this.progress = 0,
    this.notes = const [],
  });

  int get pagesRead {
    return ((book.numberOfPages ?? 0) * progress / 100)
        .round();
  }

  ReadingEntry copyWith({
    String? status,
    double? progress,
    List<String>? notes,
  }) {
    return ReadingEntry(
      book: book,
      dateAdded: dateAdded,
      status: status ?? this.status,
      progress: progress ?? this.progress,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'book': book.toJson(),
      'status': status,
      'progress': progress,
      'notes': notes,
      'dateAdded': dateAdded.toIso8601String(),
    };
  }

  factory ReadingEntry.fromJson(Map<String, dynamic> json) {
    return ReadingEntry(
      book: Book.fromJson(
        Map<String, dynamic>.from(json['book'] as Map),
      ),
      status: json['status'] as String? ?? 'Want to read',
      progress: ((json['progress'] as num?)?.toDouble() ?? 0)
          .clamp(0.0, 100.0)
          .toDouble(),
      notes: (json['notes'] as List?)
              ?.whereType<String>()
              .toList() ??
          [],
      dateAdded: DateTime.tryParse(
            json['dateAdded']?.toString() ?? '',
          ) ??
          DateTime.now(),
    );
  }
}
