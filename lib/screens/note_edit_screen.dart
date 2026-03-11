import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:permission_handler/permission_handler.dart';
import '../models/note.dart';
import '../providers/note_provider.dart';
import '../providers/app_provider.dart';

class NoteEditScreen extends StatefulWidget {
  final Note? note;
  const NoteEditScreen({super.key, this.note});

  @override
  State<NoteEditScreen> createState() => _NoteEditScreenState();
}

class _NoteEditScreenState extends State<NoteEditScreen> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  Timer? _autoSaveTimer;
  Note? _currentNote;
  
  // Mood Tracker State
  String? _selectedMood;
  final List<Map<String, String>> _moods = [
    {'emoji': '😊', 'label': 'Senang'},
    {'emoji': '😢', 'label': 'Sedih'},
    {'emoji': '😡', 'label': 'Marah'},
    {'emoji': '😴', 'label': 'Lelah'},
  ];

  // Image Picker State
  File? _imageFile;
  final ImagePicker _picker = ImagePicker();

  // Speech to Text State
  late stt.SpeechToText _speech;
  bool _isListening = false;

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
    _currentNote = widget.note;
    if (_currentNote != null) {
      _titleController.text = _currentNote!.title;
      _contentController.text = _currentNote!.content;
      _selectedMood = _currentNote!.mood;
      if (_currentNote!.imagePath != null) {
        _imageFile = File(_currentNote!.imagePath!);
      }
    }
  }

  @override
  void dispose() {
    _autoSaveTimer?.cancel();
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final pickedFile = await _picker.pickImage(source: source);
    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
      });
      _onChanged();
    }
  }

  void _listen() async {
    if (!_isListening) {
      bool available = await _speech.initialize();
      if (available) {
        setState(() => _isListening = true);
        _speech.listen(
          onResult: (val) => setState(() {
            _contentController.text = _contentController.text + " " + val.recognizedWords;
            _onChanged();
          }),
        );
      }
    } else {
      setState(() => _isListening = false);
      _speech.stop();
    }
  }

  void _onChanged() {
    if (_autoSaveTimer?.isActive ?? false) _autoSaveTimer!.cancel();
    _autoSaveTimer = Timer(const Duration(seconds: 2), () {
      _autoSave();
    });
  }

  Future<void> _autoSave() async {
    final title = _titleController.text;
    final content = _contentController.text;

    if (title.isEmpty && content.isEmpty && _imageFile == null) return;

    final noteProvider = context.read<NoteProvider>();

    if (_currentNote == null) {
      final newNote = Note(
        title: title.isEmpty ? 'Untitled' : title,
        content: content,
        date: DateTime.now().toIso8601String(),
        mood: _selectedMood,
        imagePath: _imageFile?.path,
      );
      await noteProvider.addNote(newNote);
      
      final notes = noteProvider.notes;
      if (notes.isNotEmpty) {
        setState(() {
          _currentNote = notes.first;
        });
      }
    } else {
      final updatedNote = Note(
        id: _currentNote!.id,
        title: title.isEmpty ? 'Untitled' : title,
        content: content,
        date: DateTime.now().toIso8601String(),
        mood: _selectedMood,
        imagePath: _imageFile?.path,
      );
      await noteProvider.updateNote(updatedNote);
    }
  }

  void _saveAndExit() async {
    // Pastikan timer autosave dibatalkan agar tidak bentrok
    if (_autoSaveTimer?.isActive ?? false) _autoSaveTimer!.cancel();
    
    // Simpan secara manual sebelum keluar
    final title = _titleController.text;
    final content = _contentController.text;

    // Jika kosong semua, tidak perlu simpan
    if (title.isEmpty && content.isEmpty && _imageFile == null) {
      Navigator.pop(context);
      return;
    }

    final noteProvider = context.read<NoteProvider>();
    final appProvider = context.read<AppProvider>();

    try {
      if (_currentNote == null) {
        final newNote = Note(
          title: title.isEmpty ? 'Untitled' : title,
          content: content,
          date: DateTime.now().toIso8601String(),
          mood: _selectedMood,
          imagePath: _imageFile?.path,
        );
        print("Mencoba simpan catatan baru: ${newNote.title}");
        await noteProvider.addNote(newNote);
      } else {
        final updatedNote = Note(
          id: _currentNote!.id,
          title: title.isEmpty ? 'Untitled' : title,
          content: content,
          date: _currentNote!.date, // Gunakan tanggal asli catatan
          mood: _selectedMood,
          imagePath: _imageFile?.path,
        );
        print("Mencoba update catatan ID: ${updatedNote.id}");
        await noteProvider.updateNote(updatedNote);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(appProvider.translate('saved')),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      print("ERROR SIMPAN: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal menyimpan catatan: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_currentNote == null ? 'Tambah Catatan' : 'Edit Catatan'),
        actions: [
          IconButton(
            icon: Icon(_isListening ? Icons.mic : Icons.mic_none, color: _isListening ? Colors.red : null),
            onPressed: _listen,
          ),
          IconButton(
            icon: const Icon(Icons.check),
            onPressed: _saveAndExit,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Mood Selector
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: _moods.map((mood) {
                return GestureDetector(
                  onTap: () {
                    setState(() => _selectedMood = mood['emoji']);
                    _onChanged();
                  },
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _selectedMood == mood['emoji'] ? Colors.teal.withValues(alpha: 0.2) : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: _selectedMood == mood['emoji'] ? Colors.teal : Colors.transparent),
                    ),
                    child: Text(mood['emoji']!, style: const TextStyle(fontSize: 30)),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _titleController,
              onChanged: (_) => _onChanged(),
              decoration: const InputDecoration(
                hintText: 'Judul',
                border: InputBorder.none,
                hintStyle: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const Divider(),
            if (_imageFile != null)
              Stack(
                children: [
                  Container(
                    margin: const EdgeInsets.symmetric(vertical: 10),
                    height: 200,
                    width: double.infinity,
                    child: Image.file(_imageFile!, fit: BoxFit.cover),
                  ),
                  Positioned(
                    right: 5,
                    top: 15,
                    child: CircleAvatar(
                      backgroundColor: Colors.black54,
                      child: IconButton(
                        icon: const Icon(Icons.close, color: Colors.white),
                        onPressed: () {
                          setState(() => _imageFile = null);
                          _onChanged();
                        },
                      ),
                    ),
                  )
                ],
              ),
            TextField(
              controller: _contentController,
              onChanged: (_) => _onChanged(),
              maxLines: null,
              decoration: const InputDecoration(
                hintText: 'Tulis sesuatu...',
                border: InputBorder.none,
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomAppBar(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            IconButton(
              icon: const Icon(Icons.photo_library),
              onPressed: () => _pickImage(ImageSource.gallery),
            ),
            IconButton(
              icon: const Icon(Icons.camera_alt),
              onPressed: () => _pickImage(ImageSource.camera),
            ),
          ],
        ),
      ),
    );
  }
}
