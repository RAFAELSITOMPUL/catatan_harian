import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'dart:convert';
import 'dart:math';

class SecurityHelper {
  static const _storage = FlutterSecureStorage();
  static const _keyName = 'encryption_key';

  static Future<String> _getOrCreateKey() async {
    String? key = await _storage.read(key: _keyName);
    if (key == null) {
      final random = Random.secure();
      final values = List<int>.generate(32, (i) => random.nextInt(256));
      key = base64Url.encode(values);
      await _storage.write(key: _keyName, value: key);
    }
    return key;
  }

  // Baru: Kunci untuk SQLCipher (Enkripsi File DB)
  static Future<String> getOrCreateDBKey() async {
    String? key = await _storage.read(key: 'db_password');
    if (key == null) {
      final random = Random.secure();
      final values = List<int>.generate(64, (i) => random.nextInt(256));
      key = base64Url.encode(values);
      await _storage.write(key: 'db_password', value: key);
    }
    return key;
  }

  // Simple XOR encryption for demonstration (as a full AES implementation requires more setup)
  // In a real production app, use a package like 'encrypt' with the key from secure storage.
  static Future<String> encrypt(String text) async {
    final key = await _getOrCreateKey();
    final keyBytes = utf8.encode(key);
    final textBytes = utf8.encode(text);
    final encrypted = List<int>.generate(textBytes.length, (i) {
      return textBytes[i] ^ keyBytes[i % keyBytes.length];
    });
    return base64.encode(encrypted);
  }

  static Future<String> decrypt(String base64Text) async {
    try {
      final key = await _getOrCreateKey();
      final keyBytes = utf8.encode(key);
      final textBytes = base64.decode(base64Text);
      final decrypted = List<int>.generate(textBytes.length, (i) {
        return textBytes[i] ^ keyBytes[i % keyBytes.length];
      });
      return utf8.decode(decrypted);
    } catch (e) {
      return base64Text; // Return original if decryption fails (e.g., if it wasn't encrypted)
    }
  }
}
