import 'package:flutter/foundation.dart';
import 'package:notes_app/models/note_model.dart';
import 'package:notes_app/db/database_helper.dart';

class NoteProvider extends ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  List<Notes> _notes = [];
  bool _isLoading = false;

  List<Notes> get notes => List.unmodifiable(_notes);
  bool get isLoading => _isLoading;

  NoteProvider() {
    _dbHelper.addListener(_onDbChange);
    _initLoad();
  }

  Future<void> _initLoad() async {
    await fetchNotes();
  }

  @override
  void dispose() {
    _dbHelper.removeListener(_onDbChange);
    super.dispose();
  }

  Future<void> _onDbChange() async {
    await fetchNotes();
  }

  void _setLoading(bool value) {
    if (_isLoading != value) {
      _isLoading = value;
      notifyListeners();
    }
  }

  Future<void> fetchNotes() async {
    _setLoading(true);
    _notes = await _dbHelper.showNotes();
    _setLoading(false);
  }

  Future<void> addNote(Notes note) async {
    _setLoading(true);
    await _dbHelper.addNote(note);
    _setLoading(false);
  }

  Future<void> updateNote(Notes note) async {
    _setLoading(true);
    await _dbHelper.updateNote(note);
    _setLoading(false);
  }

  Future<void> deleteNote(int id) async {
    _setLoading(true);
    await _dbHelper.deleteNote(id);
    _setLoading(false);
  }
}
