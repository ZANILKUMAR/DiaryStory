import 'package:test/test.dart';
import 'package:diary_story/core/services/encryption_service.dart';

void main() {
  group('EncryptionService', () {
    test('hashPin should return consistent hashes', () {
      const pin = '1234';
      final hash1 = EncryptionService.hashPin(pin);
      final hash2 = EncryptionService.hashPin(pin);
      
      expect(hash1, equals(hash2));
    });

    test('verifyPin should return true for correct PIN', () {
      const pin = '1234';
      final hashedPin = EncryptionService.hashPin(pin);
      final isValid = EncryptionService.verifyPin(pin, hashedPin);
      
      expect(isValid, true);
    });

    test('verifyPin should return false for incorrect PIN', () {
      const correctPin = '1234';
      const wrongPin = '5678';
      final hashedPin = EncryptionService.hashPin(correctPin);
      final isValid = EncryptionService.verifyPin(wrongPin, hashedPin);
      
      expect(isValid, false);
    });

    test('encryptContent should return different content', () {
      const content = 'My secret diary entry';
      final encrypted = EncryptionService.encryptContent(content, null);
      
      expect(encrypted, isNot(content));
      expect(encrypted, contains(':'));
    });

    test('decryptContent should return original content', () {
      const originalContent = 'My secret diary entry';
      final encrypted = EncryptionService.encryptContent(originalContent, null);
      final decrypted = EncryptionService.decryptContent(encrypted, null);
      
      expect(decrypted, equals(originalContent));
    });

    test('decryptContent should return null for invalid input', () {
      const invalidEncrypted = 'invalid-data';
      final decrypted = EncryptionService.decryptContent(invalidEncrypted, null);
      
      expect(decrypted, isNull);
    });

    test('encryptContent with custom key should require same key to decrypt', () {
      const content = 'Secret message';
      const key = 'custom-key-123';
      final encrypted = EncryptionService.encryptContent(content, key);
      
      // Should fail with different key
      final decryptedWithWrongKey = EncryptionService.decryptContent(encrypted, 'wrong-key');
      expect(decryptedWithWrongKey, isNull);
      
      // Should succeed with correct key
      final decryptedWithCorrectKey = EncryptionService.decryptContent(encrypted, key);
      expect(decryptedWithCorrectKey, equals(content));
    });
  });
}
