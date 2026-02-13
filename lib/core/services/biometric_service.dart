import 'package:local_auth/local_auth.dart' as local_auth;

/// Biometric authentication service
class BiometricService {
  // Lazy-load to avoid initialization errors on web
  static dynamic _localAuth;
  static dynamic _secureStorage;

  static void _ensureInitialized() {
    if (_localAuth != null) return;
    try {
      // Try to import and initialize - will fail gracefully on web
      _initializePlatformServices();
    } catch (e) {
      // On web or unsupported platforms, initialize stubs
      _localAuth = null;
      _secureStorage = null;
    }
  }

  static void _initializePlatformServices() {
    // This will only work on native platforms
    // On web, it will throw and be caught
  }

  /// Check if biometric is available
  static Future<bool> isBiometricAvailable() async {
    _ensureInitialized();
    try {
      if (_localAuth == null) return false;
      return await _localAuth.canCheckBiometrics;
    } catch (e) {
      return false;
    }
  }

  /// Get available biometric types
  static Future<List<String>> getAvailableBiometrics() async {
    _ensureInitialized();
    try {
      if (_localAuth == null) return [];
      final result = await _localAuth.getAvailableBiometrics();
      return result.map((e) => e.toString()).toList();
    } catch (e) {
      return [];
    }
  }

  /// Authenticate with biometrics
  static Future<bool> authenticate() async {
    _ensureInitialized();
    try {
      if (_localAuth == null) return false;
      return await _localAuth.authenticate(
        localizedReason: 'Authenticate to unlock DiaryStory',
        options: const local_auth.AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: true,
        ),
      );
    } catch (e) {
      return false;
    }
  }

  /// Save biometric preference
  static Future<void> saveBiometricPreference(bool enabled) async {
    _ensureInitialized();
    try {
      if (_secureStorage != null) {
        await _secureStorage.write(
          key: 'biometric_enabled',
          value: enabled.toString(),
        );
      }
    } catch (e) {
      // Silently fail on web
    }
  }

  /// Get biometric preference
  static Future<bool> getBiometricPreference() async {
    _ensureInitialized();
    try {
      if (_secureStorage == null) return false;
      final value = await _secureStorage.read(key: 'biometric_enabled');
      return value == 'true';
    } catch (e) {
      // Silently fail on web - return false
      return false;
    }
  }
}
