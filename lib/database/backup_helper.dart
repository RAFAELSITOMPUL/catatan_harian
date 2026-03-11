import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:share_plus/share_plus.dart';
import 'database_helper.dart';
import '../models/note.dart';

class BackupHelper {
  static Future<String?> exportToJSON() async {
    try {
      // 1. Minta Izin Storage
      if (Platform.isAndroid) {
        if (!await Permission.storage.request().isGranted && 
            !await Permission.manageExternalStorage.request().isGranted) {
          return "Izin ditolak";
        }
      }

      final dbHelper = DatabaseHelper();
      final notes = await dbHelper.queryAllNotes();
      
      List<Map<String, dynamic>> jsonList = notes.map((n) => n.toMap()).toList();
      String jsonString = jsonEncode(jsonList);

      // 2. Simpan di folder Document/Temporary yang aman
      final directory = await getApplicationDocumentsDirectory();
      final filePath = '${directory.path}/backup_diary_${DateTime.now().millisecondsSinceEpoch}.json';
      final file = File(filePath);
      await file.writeAsString(jsonString);

      // 3. Gunakan Share Plus agar user bisa pilih simpan di mana atau kirim ke WA/Email
      await Share.shareXFiles([XFile(filePath)], text: 'Backup Catatan Harian');
      
      return filePath;
    } catch (e) {
      print("Export Error: $e");
      return null;
    }
  }

  static Future<bool> importFromJSON() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
      );

      if (result != null) {
        File file = File(result.files.single.path!);
        String content = await file.readAsString();
        List<dynamic> jsonList = jsonDecode(content);
        
        final dbHelper = DatabaseHelper();
        for (var item in jsonList) {
          await dbHelper.insertNote(Note.fromMap(item));
        }
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }
}
