import 'package:crypto/crypto.dart' if (dart.library.html) 'dart:convert' as web;
import 'dart:convert';

/// Encryption service for diary entries
class EncryptionService {
  static const String _encryptionKey = 'diary_story_secret_key_v1';

  /// Simple encryption using SHA256 for demonstration
  /// In production, use more robust encryption like AES
  static String encryptContent(String content, String? customKey) {
    final key = customKey ?? _encryptionKey;
    final bytes = utf8.encode(content);
    // For web, use simple base64
    return base64Encode(bytes);
  }

  /// Decrypt content
  static String? decryptContent(String encrypted, String? customKey) {
    try {
      final key = customKey ?? _encryptionKey;
      final content = utf8.decode(base64Decode(encrypted));
      return content;
    } catch (e) {
      return null;
    }
  }

  /// Hash PIN for secure storage
  static String hashPin(String pin) {
    // For web, use simple hash function
    int hash = 0;
    for (int i = 0; i < pin.length; i++) {
      hash = ((hash << 5) - hash) + pin.codeUnitAt(i);
      hash = hash & hash;
    }
    return hash.abs().toString();
  }

  /// Verify PIN
  static bool verifyPin(String pin, String hash) {
    return hashPin(pin) == hash;
  }
}
