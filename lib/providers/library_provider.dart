
import 'package:flutter/foundation.dart';
import '../models/book.dart';
import '../models/reading_entry.dart';
import '../services/storage_service.dart';

class LibraryProvider extends ChangeNotifier {
  List<ReadingEntry> _entries = [];

  bool _isLoading = true;
  String? _storageError;

  Future<void> _saveQueue = Future<void>.value();

  List<ReadingEntry> get entries =>
      List.unmodifiable(_entries);

  bool get isLoading => _isLoading;

  String? get storageError => _storageError;

  int get totalBooks => _entries.length;

  int get wantToReadCount => _entries
      .where((entry) => entry.status == 'Want to read')
      .length;

  int get readingCount => _entries
      .where((entry) => entry.status == 'Reading')
      .length;

  int get completedCount => _entries
      .where((entry) => entry.status == 'Completed')
      .length;

  int get totalPagesRead => _entries.fold<int>(
        0,
        (total, entry) => total + entry.pagesRead,
      );

  double get averageProgress {
    if (_entries.isEmpty) return 0;

    final total = _entries.fold<double>(
      0,
      (sum, entry) => sum + entry.progress,
    );

    return total / _entries.length;
  }

  Future<void> loadLibrary() async {
    _isLoading = true;
    _storageError = null;
    notifyListeners();

    try {
      _entries = await StorageService.loadLibrary();
    } catch (e) {
      _storageError = 'Unable to load your library.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _saveLibrary() {
    final snapshot = List<ReadingEntry>.of(_entries);

    _saveQueue = _saveQueue.then((_) async {
      try {
        await StorageService.saveLibrary(snapshot);
        _storageError = null;
      } catch (e) {
        _storageError = 'Unable to save your changes.';
      }

      notifyListeners();
    });

    return _saveQueue;
  }

  bool isSaved(String bookId) {
    return _entries.any(
      (entry) => entry.book.id == bookId,
    );
  }

  ReadingEntry? getEntry(String bookId) {
    for (final entry in _entries) {
      if (entry.book.id == bookId) {
        return entry;
      }
    }

    return null;
  }

  List<ReadingEntry> filterByStatus(String status) {
    if (status == 'All') {
      return entries;
    }

    return _entries
        .where((entry) => entry.status == status)
        .toList();
  }

  Future<void> addBook(Book book) async {
    if (_isLoading || isSaved(book.id)) return;

    _entries.insert(
      0,
      ReadingEntry(
        book: book,
        dateAdded: DateTime.now(),
      ),
    );

    notifyListeners();
    await _saveLibrary();
  }

  Future<void> removeBook(String bookId) async {
    if (_isLoading) return;

    _entries.removeWhere(
      (entry) => entry.book.id == bookId,
    );

    notifyListeners();
    await _saveLibrary();
  }

  Future<void> updateStatus(
    String bookId,
    String status,
  ) async {
    if (_isLoading) return;

    final index = _entries.indexWhere(
      (entry) => entry.book.id == bookId,
    );

    if (index == -1) return;

    double progress = _entries[index].progress;

    if (status == 'Completed') {
      progress = 100;
    } else if (status == 'Want to read') {
      progress = 0;
    } else if (status == 'Reading' && progress == 100) {
      progress = 0;
    }

    _entries[index] = _entries[index].copyWith(
      status: status,
      progress: progress,
    );

    notifyListeners();
    await _saveLibrary();
  }

  Future<void> updateProgress(
    String bookId,
    double progress,
  ) async {
    if (_isLoading) return;

    final index = _entries.indexWhere(
      (entry) => entry.book.id == bookId,
    );

    if (index == -1) return;

    progress = progress.clamp(0.0, 100.0).toDouble();

    String status;

    if (progress == 100) {
      status = 'Completed';
    } else if (progress == 0) {
      status = 'Want to read';
    } else {
      status = 'Reading';
    }

    _entries[index] = _entries[index].copyWith(
      progress: progress,
      status: status,
    );

    notifyListeners();
    await _saveLibrary();
  }

  Future<void> addNote(
    String bookId,
    String note,
  ) async {
    if (_isLoading || note.trim().isEmpty) return;

    final index = _entries.indexWhere(
      (entry) => entry.book.id == bookId,
    );

    if (index == -1) return;

    final notes = List<String>.from(
      _entries[index].notes,
    );

    notes.add(note.trim());

    _entries[index] = _entries[index].copyWith(
      notes: notes,
    );

    notifyListeners();
    await _saveLibrary();
  }

  Future<void> editNote(
    String bookId,
    int noteIndex,
    String newNote,
  ) async {
    if (_isLoading || newNote.trim().isEmpty) return;

    final index = _entries.indexWhere(
      (entry) => entry.book.id == bookId,
    );

    if (index == -1) return;

    final notes = List<String>.from(
      _entries[index].notes,
    );

    if (noteIndex < 0 || noteIndex >= notes.length) {
      return;
    }

    notes[noteIndex] = newNote.trim();

    _entries[index] = _entries[index].copyWith(
      notes: notes,
    );

    notifyListeners();
    await _saveLibrary();
  }

  Future<void> deleteNote(
    String bookId,
    int noteIndex,
  ) async {
    if (_isLoading) return;

    final index = _entries.indexWhere(
      (entry) => entry.book.id == bookId,
    );

    if (index == -1) return;

    final notes = List<String>.from(
      _entries[index].notes,
    );

    if (noteIndex < 0 || noteIndex >= notes.length) {
      return;
    }

    notes.removeAt(noteIndex);

    _entries[index] = _entries[index].copyWith(
      notes: notes,
    );

    notifyListeners();
    await _saveLibrary();
  }
}
