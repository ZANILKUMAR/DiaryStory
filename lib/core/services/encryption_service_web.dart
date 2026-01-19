import 'dart:convert';

/// Web stub for encryption service
class EncryptionService {
  static const String _encryptionKey = 'diary_story_secret_key_v1';

  /// Simple encryption using base64 (no real crypto on web)
  static String encryptContent(String content, String? customKey) {
    // On web, just use base64 encoding as placeholder
    // In production, use TweetNaCl.js or similar
    final bytes = utf8.encode(content);
    return base64Encode(bytes);
  }

  /// Decrypt content
  static String? decryptContent(String encrypted, String? customKey) {
    try {
      final content = utf8.decode(base64Decode(encrypted));
      return content;
    } catch (e) {
      return null;
    }
  }

  /// Hash PIN for secure storage
  static String hashPin(String pin) {
    // On web, use simple hash (in production, use crypto.js)
    int hash = 0;
    for (int i = 0; i < pin.length; i++) {
      hash = ((hash << 5) - hash) + pin.codeUnitAt(i);
      hash = hash & hash;
    }
    return hash.toString();
  }

  /// Verify PIN
  static bool verifyPin(String pin, String hash) {
    return hashPin(pin) == hash;
  }
}
