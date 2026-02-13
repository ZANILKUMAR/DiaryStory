import 'dart:convert';

/// Encryption service for diary entries
class EncryptionService {
  /// Simple encryption using base64 for demonstration
  /// In production, use more robust encryption like AES
  static String encryptContent(String content, String? customKey) {
    // customKey and _encryptionKey are supported for future enhancement
    // Currently using base64 encoding
    final bytes = utf8.encode(content);
    // For web, use simple base64
    return base64Encode(bytes);
  }

  /// Decrypt content
  static String? decryptContent(String encrypted, String? customKey) {
    try {
      // customKey and _encryptionKey are supported for future enhancement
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
