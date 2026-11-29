
class Book {
  final String id;
  final String title;
  final String author;
  final int? coverId;
  final int? firstPublishYear;
  final int? numberOfPages;
  final double? rating;
  final List<String> subjects;

  const Book({
    required this.id,
    required this.title,
    required this.author,
    this.coverId,
    this.firstPublishYear,
    this.numberOfPages,
    this.rating,
    this.subjects = const [],
  });

  String? get coverUrl {
    if (coverId == null) return null;
    return 'https://covers.openlibrary.org/b/id/$coverId-M.jpg';
  }

  String? get largeCoverUrl {
    if (coverId == null) return null;
    return 'https://covers.openlibrary.org/b/id/$coverId-L.jpg';
  }

  factory Book.fromJson(Map<String, dynamic> json) {
    final authors = json['author_name'];
    final subjects = json['subject'];

    return Book(
      id: json['key'] as String? ?? '',
      title: json['title'] as String? ?? 'Unknown Title',
      author: authors is List && authors.isNotEmpty
          ? authors.join(', ')
          : 'Unknown Author',
      coverId: (json['cover_i'] as num?)?.toInt(),
      firstPublishYear:
          (json['first_publish_year'] as num?)?.toInt(),
      numberOfPages:
          (json['number_of_pages_median'] as num?)?.toInt(),
      rating: (json['ratings_average'] as num?)?.toDouble(),
      subjects: subjects is List
          ? subjects.whereType<String>().toList()
          : const [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'key': id,
      'title': title,
      'author_name': [author],
      'cover_i': coverId,
      'first_publish_year': firstPublishYear,
      'number_of_pages_median': numberOfPages,
      'ratings_average': rating,
      'subject': subjects,
    };
  }
}
