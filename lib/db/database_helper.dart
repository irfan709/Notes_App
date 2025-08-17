import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:notes_app/models/note_model.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper extends ChangeNotifier {
  DatabaseHelper._internal();

  static final DatabaseHelper _instance = DatabaseHelper._internal();

  static DatabaseHelper get instance => _instance;

  static Database? _database;

  List<Notes>? _cachedNotes;
  bool _isCacheDirty = true;

  Future<Database> get database async {
    return _database ??= await _initDatabase();
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'notes_database.db');
    return openDatabase(path, version: 1, onCreate: _onCreate);
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE notes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        timeStamp TEXT NOT NULL
      )
    ''');
  }

  Future<int> addNote(Notes note) async {
    final db = await database;
    final id = await db.insert(
      'notes',
      note.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    _isCacheDirty = true;
    await _notifyChange();
    return id;
  }

  Future<int> updateNote(Notes note) async {
    final db = await database;
    final count = await db.update(
      'notes',
      note.toMap(),
      where: 'id = ?',
      whereArgs: [note.id],
    );
    _isCacheDirty = true;
    await _notifyChange();
    return count;
  }

  Future<int> deleteNote(int id) async {
    final db = await database;
    final count = await db.delete('notes', where: 'id = ?', whereArgs: [id]);
    _isCacheDirty = true;
    await _notifyChange();
    return count;
  }

  Future<List<Notes>> showNotes({bool forceRefresh = false}) async {
    if (_cachedNotes != null && !_isCacheDirty && !forceRefresh) {
      return _cachedNotes!;
    }
    final db = await database;
    final result = await db.query('notes', orderBy: 'timeStamp DESC');
    _cachedNotes = result.map((note) => Notes.fromMap(note)).toList();
    _isCacheDirty = false;
    return _cachedNotes!;
  }

  Future<void> _notifyChange() async {
    await showNotes(forceRefresh: true);
    notifyListeners();
  }
}
