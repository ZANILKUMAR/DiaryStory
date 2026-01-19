import 'package:crypto/crypto.dart';
import 'dart:convert';

/// Encryption service for diary entries
class EncryptionService {
  static const String _encryptionKey = 'diary_story_secret_key_v1';

  /// Simple encryption using SHA256 for demonstration
  /// In production, use more robust encryption like AES
  static String encryptContent(String content, String? customKey) {
    final key = customKey ?? _encryptionKey;
    final bytes = utf8.encode(content);
    final hmacResult = Hmac(sha256, utf8.encode(key)).convert(bytes);
    return base64Encode(bytes) + ':' + hmacResult.toString();
  }

  /// Decrypt content
  static String? decryptContent(String encrypted, String? customKey) {
    try {
      final key = customKey ?? _encryptionKey;
      final parts = encrypted.split(':');
      if (parts.length != 2) return null;

      final content = utf8.decode(base64Decode(parts[0]));
      final bytes = utf8.encode(content);
      final expectedHmac = Hmac(sha256, utf8.encode(key)).convert(bytes).toString();

      if (expectedHmac != parts[1]) return null;
      return content;
    } catch (e) {
      return null;
    }
  }

  /// Hash PIN for secure storage
  static String hashPin(String pin) {
    return sha256.convert(utf8.encode(pin)).toString();
  }

  /// Verify PIN
  static bool verifyPin(String pin, String hash) {
    return sha256.convert(utf8.encode(pin)).toString() == hash;
  }
}
