/// Web stub for biometric service
class BiometricService {
  /// Check if biometric is available (always false on web)
  static Future<bool> isBiometricAvailable() async {
    return false;
  }

  /// Get available biometric types (empty on web)
  static Future<List<BiometricType>> getAvailableBiometrics() async {
    return [];
  }

  /// Authenticate with biometrics (always fails on web)
  static Future<bool> authenticate() async {
    return false;
  }

  /// Save biometric preference (no-op on web)
  static Future<void> saveBiometricPreference(bool enabled) async {
    // No-op on web
  }

  /// Get biometric preference (always false on web)
  static Future<bool> getBiometricPreference() async {
    return false;
  }
}

/// Stub for BiometricType enum
class BiometricType {
  final String name;
  const BiometricType(this.name);
}
