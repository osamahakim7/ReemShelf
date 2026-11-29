
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/reading_entry.dart';

class StorageService {
  static const String _libraryKey = 'bookshelf_library';

  static Future<void> saveLibrary(
    List<ReadingEntry> entries,
  ) async {
    final prefs = await SharedPreferences.getInstance();

    final jsonData = jsonEncode(
      entries.map((entry) => entry.toJson()).toList(),
    );

    final saved = await prefs.setString(
      _libraryKey,
      jsonData,
    );

    if (!saved) {
      throw Exception('Unable to save library');
    }
  }

  static Future<List<ReadingEntry>> loadLibrary() async {
    final prefs = await SharedPreferences.getInstance();

    final jsonData = prefs.getString(_libraryKey);

    if (jsonData == null) {
      return [];
    }

    final decoded = jsonDecode(jsonData) as List;

    return decoded
        .map(
          (item) => ReadingEntry.fromJson(
            Map<String, dynamic>.from(item as Map),
          ),
        )
        .toList();
  }
}
