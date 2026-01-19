import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:diary_story/core/services/encryption_service.dart';
import 'package:diary_story/core/services/biometric_service.dart';
import 'package:diary_story/core/providers/app_providers.dart';

const _secureStorage = FlutterSecureStorage();

/// Authentication provider
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});

/// PIN setup provider
final pinSetupProvider = FutureProvider.autoDispose<bool>((ref) async {
  final pin = await _secureStorage.read(key: 'user_pin');
  return pin != null;
});

/// Wrong PIN attempts provider
final wrongPinAttemptsProvider = StateProvider<int>((ref) => 0);

/// Locked state provider
final isLockedProvider = StateProvider<bool>((ref) => true);

/// Auto-lock timer provider
final autoLockTimerProvider = StateProvider<Duration>((ref) => const Duration(minutes: 5));

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier() : super(const AuthState.initial()) {
    _initialize();
  }

  Future<void> _initialize() async {
    final isFirstLaunch = await _secureStorage.read(key: 'is_first_launch') == null;
    state = state.copyWith(isFirstLaunch: isFirstLaunch);
  }

  /// Set PIN for the first time
  Future<bool> setupPin(String pin) async {
    try {
      final hashedPin = EncryptionService.hashPin(pin);
      await _secureStorage.write(key: 'user_pin', value: hashedPin);
      await _secureStorage.write(key: 'is_first_launch', value: 'false');
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Authenticate with PIN
  Future<bool> authenticateWithPin(String pin) async {
    try {
      final storedPin = await _secureStorage.read(key: 'user_pin');
      if (storedPin == null) return false;

      return EncryptionService.verifyPin(pin, storedPin);
    } catch (e) {
      return false;
    }
  }

  /// Authenticate with biometrics
  Future<bool> authenticateWithBiometrics() async {
    try {
      final isBiometricEnabled = await BiometricService.getBiometricPreference();
      if (!isBiometricEnabled) return false;

      return await BiometricService.authenticate();
    } catch (e) {
      return false;
    }
  }

  /// Enable biometric authentication
  Future<void> enableBiometric() async {
    await BiometricService.saveBiometricPreference(true);
  }

  /// Disable biometric authentication
  Future<void> disableBiometric() async {
    await BiometricService.saveBiometricPreference(false);
  }

  /// Update last activity time
  void updateLastActivity() {
    state = state.copyWith(lastActivityTime: DateTime.now());
  }

  /// Lock the app
  void lock() {
    state = state.copyWith(isAuthenticated: false);
  }

  /// Unlock the app
  void unlock() {
    state = state.copyWith(
      isAuthenticated: true,
      lastActivityTime: DateTime.now(),
    );
  }

  /// Change PIN
  Future<bool> changePin(String oldPin, String newPin) async {
    try {
      final isValid = await authenticateWithPin(oldPin);
      if (!isValid) return false;

      final hashedPin = EncryptionService.hashPin(newPin);
      await _secureStorage.write(key: 'user_pin', value: hashedPin);
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Check if decoy mode should be activated
  Future<bool> shouldEnableDecoyMode(int failedAttempts) async {
    return failedAttempts >= 3;
  }
}
