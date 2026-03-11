import 'package:sqflite_sqlcipher/sqflite.dart';
import 'package:path/path.dart';
import '../models/note.dart';
import 'security_helper.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  factory DatabaseHelper() => _instance;

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    // Mengubah nama file ke 'notes_v2.db' untuk menghindari konflik enkripsi dengan database lama
    String path = join(await getDatabasesPath(), 'notes_v2.db');
    final dbPassword = await SecurityHelper.getOrCreateDBKey();
    
    return await openDatabase(
      path,
      version: 2,
      password: dbPassword, // Mengaktifkan SQLCipher
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE notes(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT,
        content TEXT,
        date TEXT,
        mood TEXT,
        image_path TEXT
      )
    ''');
  }

  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE notes ADD COLUMN mood TEXT');
      await db.execute('ALTER TABLE notes ADD COLUMN image_path TEXT');
    }
  }

  Future<int> insertNote(Note note) async {
    Database db = await database;
    // Tetap gunakan XOR enkripsi untuk data sensitif di dalam DB terenkripsi (Double Security)
    final encryptedTitle = await SecurityHelper.encrypt(note.title);
    final encryptedContent = await SecurityHelper.encrypt(note.content);
    
    return await db.insert('notes', {
      'title': encryptedTitle,
      'content': encryptedContent,
      'date': note.date,
      'mood': note.mood,
      'image_path': note.imagePath, // Pastikan ini sesuai dengan nama kolom di DB
    });
  }

  Future<List<Note>> queryAllNotes() async {
    Database db = await database;
    final List<Map<String, dynamic>> maps = await db.query('notes', orderBy: 'date DESC');
    
    List<Note> notes = [];
    for (var map in maps) {
      final decryptedTitle = await SecurityHelper.decrypt(map['title'] ?? '');
      final decryptedContent = await SecurityHelper.decrypt(map['content'] ?? '');
      
      notes.add(Note(
        id: map['id'],
        title: decryptedTitle,
        content: decryptedContent,
        date: map['date'] ?? DateTime.now().toIso8601String(),
        mood: map['mood'],
        imagePath: map['image_path'], // Pastikan map key sesuai nama kolom DB
      ));
    }
    return notes;
  }

  Future<List<Note>> queryNotesByDate(String datePrefix) async {
    Database db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'notes', 
      where: 'date LIKE ?', 
      whereArgs: ['$datePrefix%'],
      orderBy: 'date DESC'
    );
    
    List<Note> notes = [];
    for (var map in maps) {
      final decryptedTitle = await SecurityHelper.decrypt(map['title']);
      final decryptedContent = await SecurityHelper.decrypt(map['content']);
      
      notes.add(Note(
        id: map['id'],
        title: decryptedTitle,
        content: decryptedContent,
        date: map['date'],
        mood: map['mood'],
        imagePath: map['image_path'],
      ));
    }
    return notes;
  }

  Future<int> updateNote(Note note) async {
    Database db = await database;
    final encryptedTitle = await SecurityHelper.encrypt(note.title);
    final encryptedContent = await SecurityHelper.encrypt(note.content);

    return await db.update(
      'notes',
      {
        'title': encryptedTitle,
        'content': encryptedContent,
        'date': note.date,
        'mood': note.mood,
        'image_path': note.imagePath,
      },
      where: 'id = ?',
      whereArgs: [note.id],
    );
  }

  Future<int> deleteNote(int id) async {
    Database db = await database;
    return await db.delete(
      'notes',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Note>> searchNotes(String query) async {
    List<Note> allNotes = await queryAllNotes();
    return allNotes.where((note) {
      return note.title.toLowerCase().contains(query.toLowerCase()) ||
             note.content.toLowerCase().contains(query.toLowerCase());
    }).toList();
  }
}
