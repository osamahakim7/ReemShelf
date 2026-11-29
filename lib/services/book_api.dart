
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/book.dart';

class BookApi {
  static const String baseUrl = 'openlibrary.org';

  static Future<List<Book>> searchBooks(String query) async {
    if (query.trim().isEmpty) {
      return [];
    }

    final url = Uri.https(
      baseUrl,
      '/search.json',
      {
        'q': query.trim(),
        'limit': '20',
        'fields':
            'key,title,author_name,cover_i,first_publish_year,number_of_pages_median',
      },
    );

    final response = await http
        .get(url)
        .timeout(const Duration(seconds: 20));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List<dynamic> books = data['docs'];

      return books
          .map((item) => Book.fromJson(item))
          .where((book) => book.id.isNotEmpty)
          .toList();
    } else {
      throw Exception(
        'Failed to load books: ${response.statusCode}',
      );
    }
  }

  static Future<List<Book>> getFeaturedBooks() {
    return searchBooks('subject:fiction');
  }
}
