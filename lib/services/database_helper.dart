import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/note.dart';

/// Service class untuk mengelola database Hive
/// Support untuk Web, Android, iOS, Windows, Linux, macOS
class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Box? _notesBox;
  static const String _boxName = 'notes';
  static const _uuid = Uuid();

  // Private constructor
  DatabaseHelper._internal();

  // Factory constructor untuk mengembalikan singleton instance
  factory DatabaseHelper() => _instance;

  /// Inisialisasi Hive
  static Future<void> initialize() async {
    await Hive.initFlutter();
    _notesBox = await Hive.openBox(_boxName);
    
    // Insert sample data jika kosong
    if (_notesBox!.isEmpty) {
      await _insertSampleData();
    }
  }

  /// Getter untuk box
  Box get _box {
    if (_notesBox == null) {
      throw Exception('Database belum diinisialisasi. Panggil DatabaseHelper.initialize() terlebih dahulu.');
    }
    return _notesBox!;
  }

  /// Insert data contoh untuk demo
  static Future<void> _insertSampleData() async {
    final sampleNotes = [
      {
        'id': _uuid.v4(),
        'title': 'Selamat Datang! 👋',
        'content':
            'Ini adalah aplikasi catatan sederhana dengan Hive database. Anda bisa membuat, membaca, mengubah, dan menghapus catatan.',
        'category': 'General',
        'createdAt': DateTime.now().toIso8601String(),
        'updatedAt': DateTime.now().toIso8601String(),
        'isPinned': true,
      },
      {
        'id': _uuid.v4(),
        'title': 'Tips Produktivitas',
        'content':
            '1. Buat daftar tugas harian\n2. Prioritaskan tugas penting\n3. Istirahat teratur\n4. Review progress di akhir hari',
        'category': 'Work',
        'createdAt': DateTime.now().subtract(const Duration(days: 1)).toIso8601String(),
        'updatedAt': DateTime.now().subtract(const Duration(days: 1)).toIso8601String(),
        'isPinned': false,
      },
      {
        'id': _uuid.v4(),
        'title': 'Ide Project Flutter',
        'content':
            '• Aplikasi todo list\n• Weather app\n• E-commerce UI\n• Chat application\n• Expense tracker',
        'category': 'Ideas',
        'createdAt': DateTime.now().subtract(const Duration(days: 2)).toIso8601String(),
        'updatedAt': DateTime.now().subtract(const Duration(days: 2)).toIso8601String(),
        'isPinned': false,
      },
    ];

    for (final note in sampleNotes) {
      await _notesBox!.put(note['id'], note);
    }
  }

  // ============ CRUD Operations ============

  /// CREATE - Menambah note baru
  Future<String> insertNote(Note note) async {
    final id = _uuid.v4();
    final newNote = Note(
      id: id,
      title: note.title,
      content: note.content,
      category: note.category,
      createdAt: note.createdAt,
      updatedAt: note.updatedAt,
      isPinned: note.isPinned,
    );
    await _box.put(id, newNote.toMap());
    return id;
  }

  /// READ - Mengambil semua notes
  Future<List<Note>> getAllNotes() async {
    final List<Note> notes = [];
    
    for (var key in _box.keys) {
      final data = _box.get(key);
      if (data != null) {
        notes.add(Note.fromMap(data));
      }
    }
    
    // Sort: pinned first, then by updatedAt descending
    notes.sort((a, b) {
      if (a.isPinned && !b.isPinned) return -1;
      if (!a.isPinned && b.isPinned) return 1;
      return b.updatedAt.compareTo(a.updatedAt);
    });
    
    return notes;
  }

  /// READ - Mengambil note berdasarkan ID
  Future<Note?> getNoteById(String id) async {
    final data = _box.get(id);
    if (data == null) return null;
    return Note.fromMap(data);
  }

  /// READ - Mengambil notes berdasarkan kategori
  Future<List<Note>> getNotesByCategory(String category) async {
    final allNotes = await getAllNotes();
    return allNotes.where((note) => note.category == category).toList();
  }

  /// READ - Mencari notes berdasarkan keyword
  Future<List<Note>> searchNotes(String keyword) async {
    final allNotes = await getAllNotes();
    final lowerKeyword = keyword.toLowerCase();
    
    return allNotes.where((note) =>
      note.title.toLowerCase().contains(lowerKeyword) ||
      note.content.toLowerCase().contains(lowerKeyword)
    ).toList();
  }

  /// UPDATE - Mengubah note
  Future<void> updateNote(Note note) async {
    final updatedNote = note.copyWith(updatedAt: DateTime.now());
    await _box.put(note.id, updatedNote.toMap());
  }

  /// UPDATE - Toggle pin status
  Future<void> togglePinNote(String id, bool isPinned) async {
    final note = await getNoteById(id);
    if (note != null) {
      final updatedNote = note.copyWith(isPinned: isPinned);
      await _box.put(id, updatedNote.toMap());
    }
  }

  /// DELETE - Menghapus note
  Future<void> deleteNote(String id) async {
    await _box.delete(id);
  }

  /// DELETE - Menghapus semua notes
  Future<void> deleteAllNotes() async {
    await _box.clear();
  }

  /// Mengambil semua kategori unik
  Future<List<String>> getAllCategories() async {
    final allNotes = await getAllNotes();
    final categories = allNotes.map((note) => note.category).toSet().toList();
    categories.sort();
    return categories;
  }

  /// Menghitung total notes
  Future<int> getNotesCount() async {
    return _box.length;
  }

  /// Menutup database
  Future<void> close() async {
    await _box.close();
  }
}
