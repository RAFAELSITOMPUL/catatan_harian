import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/note.dart';

class NoteProvider with ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  List<Note> _notes = [];
  bool _isLoading = false;

  List<Note> get notes => _notes;
  bool get isLoading => _isLoading;

  Future<void> refreshNotes() async {
    _isLoading = true;
    notifyListeners();
    _notes = await _dbHelper.queryAllNotes();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addNote(Note note) async {
    await _dbHelper.insertNote(note);
    await refreshNotes();
  }

  Future<void> updateNote(Note note) async {
    await _dbHelper.updateNote(note);
    await refreshNotes();
  }

  Future<void> deleteNote(int id) async {
    await _dbHelper.deleteNote(id);
    await refreshNotes();
  }

  Future<void> searchNotes(String query) async {
    if (query.isEmpty) {
      await refreshNotes();
    } else {
      _notes = await _dbHelper.searchNotes(query);
      notifyListeners();
    }
  }

  Future<void> filterByDate(String datePrefix) async {
    _notes = await _dbHelper.queryNotesByDate(datePrefix);
    notifyListeners();
  }
}
