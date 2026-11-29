
import 'package:flutter_test/flutter_test.dart';
import 'package:bookshelf/models/book.dart';

void main() {
  group('ReemShelf Book Model Tests', () {

    test('Book.fromJson parses complete book data correctly', () {
      final json = <String, dynamic>{
        'key': '/works/OL123W',
        'title': 'Harry Potter',
        'author_name': ['J. K. Rowling'],
        'cover_i': 12345,
        'first_publish_year': 1997,
        'number_of_pages_median': 320,
        'ratings_average': 4.5,
        'subject': ['Fantasy', 'Adventure'],
      };

      final book = Book.fromJson(json);

      expect(book.id, '/works/OL123W');
      expect(book.title, 'Harry Potter');
      expect(book.author, 'J. K. Rowling');
      expect(book.coverId, 12345);
      expect(book.firstPublishYear, 1997);
      expect(book.numberOfPages, 320);
      expect(book.rating, 4.5);
      expect(book.subjects, ['Fantasy', 'Adventure']);
    });

    test('Book handles missing data correctly', () {
      final book = Book.fromJson({});

      expect(book.id, '');
      expect(book.title, 'Unknown Title');
      expect(book.author, 'Unknown Author');
      expect(book.coverId, isNull);
      expect(book.firstPublishYear, isNull);
      expect(book.numberOfPages, isNull);
      expect(book.rating, isNull);
      expect(book.subjects, isEmpty);
    });

    test('Book handles multiple authors correctly', () {
      final book = Book.fromJson({
        'author_name': ['Author One', 'Author Two'],
      });

      expect(book.author, 'Author One, Author Two');
    });

    test('Book generates correct cover URLs', () {
      const book = Book(
        id: '/works/OL123W',
        title: 'Test Book',
        author: 'Test Author',
        coverId: 12345,
      );

      expect(
        book.coverUrl,
        'https://covers.openlibrary.org/b/id/12345-M.jpg',
      );

      expect(
        book.largeCoverUrl,
        'https://covers.openlibrary.org/b/id/12345-L.jpg',
      );
    });

    test('Book returns null URLs when cover is missing', () {
      const book = Book(
        id: '/works/OL123W',
        title: 'Test Book',
        author: 'Test Author',
      );

      expect(book.coverUrl, isNull);
      expect(book.largeCoverUrl, isNull);
    });

    test('Book converts to JSON and restores correctly', () {
      const original = Book(
        id: '/works/OL123W',
        title: 'Test Book',
        author: 'Test Author',
        coverId: 12345,
        firstPublishYear: 2020,
        numberOfPages: 250,
        rating: 4.5,
        subjects: ['Fiction', 'Adventure'],
      );

      final restored = Book.fromJson(original.toJson());

      expect(restored.id, original.id);
      expect(restored.title, original.title);
      expect(restored.author, original.author);
      expect(restored.coverId, original.coverId);
      expect(restored.firstPublishYear, original.firstPublishYear);
      expect(restored.numberOfPages, original.numberOfPages);
      expect(restored.rating, original.rating);
      expect(restored.subjects, original.subjects);
    });
  });
}
