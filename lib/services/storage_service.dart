import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/note.dart';

class StorageService extends ChangeNotifier {
  static const String _boxName = 'notesBox';
  late Box<Note> _box;
  bool _isInitialized = false;

  bool get isInitialized => _isInitialized;

  Future<void> init() async {
    if (_isInitialized) return;
    await Hive.initFlutter();
    Hive.registerAdapter(NoteAdapter());
    _box = await Hive.openBox<Note>(_boxName);
    _isInitialized = true;
    notifyListeners();
  }

  List<Note> get notes {
    if (!_isInitialized) return [];
    return _box.values.toList()..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  Future<void> addNote(Note note) async {
    await _box.put(note.id, note);
    notifyListeners();
  }

  Future<void> updateNote(Note note) async {
    note.updatedAt = DateTime.now();
    await note.save();
    notifyListeners();
  }

  Future<void> deleteNote(String id) async {
    await _box.delete(id);
    notifyListeners();
  }
}
