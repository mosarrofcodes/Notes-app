import 'package:notes_app/models/note.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

abstract class NotesRepository {
  Future<List<Note>> getNotes();
  Future<Note> addNote(Note note);
  Future<int> updateNote(Note note);
  Future<int> deleteNote(int id);
}

class NotesDatabase implements NotesRepository {
  static final NotesDatabase instance = NotesDatabase._init();

  static const _databaseName = 'notes.db';
  static const _databaseVersion = 3;
  static const _tableNotes = 'notes';

  static Database? _database;

  NotesDatabase._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB(_databaseName);
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $_tableNotes(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        date TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        color INTEGER NOT NULL,
        is_pinned INTEGER NOT NULL DEFAULT 0,
        category TEXT NOT NULL DEFAULT ''
      )
    ''');
  }

  Future<void> _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE $_tableNotes ADD COLUMN updated_at TEXT');
      await db.execute(
        'UPDATE $_tableNotes SET updated_at = date WHERE updated_at IS NULL',
      );
    }
    if (oldVersion < 3) {
      await db.execute(
        'ALTER TABLE $_tableNotes ADD COLUMN is_pinned INTEGER NOT NULL DEFAULT 0',
      );
      await db.execute(
        "ALTER TABLE $_tableNotes ADD COLUMN category TEXT NOT NULL DEFAULT ''",
      );
    }
  }

  @override
  Future<Note> addNote(Note note) async {
    final db = await instance.database;
    final id = await db.insert(_tableNotes, note.toMap());
    return note.copyWith(id: id);
  }

  @override
  Future<List<Note>> getNotes() async {
    final db = await instance.database;
    final rows = await db.query(
      _tableNotes,
      orderBy: 'is_pinned DESC, COALESCE(updated_at, date) DESC, id DESC',
    );
    return rows.map(Note.fromMap).toList();
  }

  @override
  Future<int> updateNote(Note note) async {
    final db = await instance.database;
    return db.update(
      _tableNotes,
      note.toMap(),
      where: 'id = ?',
      whereArgs: [note.id],
    );
  }

  @override
  Future<int> deleteNote(int id) async {
    final db = await instance.database;
    return db.delete(_tableNotes, where: 'id = ?', whereArgs: [id]);
  }

  Future<void> close() async {
    final db = _database;
    if (db != null) {
      await db.close();
      _database = null;
    }
  }
}
