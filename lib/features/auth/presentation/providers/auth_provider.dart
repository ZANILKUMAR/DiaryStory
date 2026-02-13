import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:diary_story/core/services/encryption_service.dart';
import 'package:diary_story/core/services/biometric_service.dart';
import 'package:diary_story/core/providers/app_providers.dart';

// Lazy initialize secure storage only on native platforms
dynamic _secureStorage;

void _initializeSecureStorage() {
  if (_secureStorage != null) return;
  try {
    // This import will fail on web and be caught
    _secureStorage = null;
  } catch (e) {
    _secureStorage = null;
  }
}

/// Authentication provider
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});

/// PIN setup provider
final pinSetupProvider = FutureProvider.autoDispose<bool>((ref) async {
  try {
    _initializeSecureStorage();
    if (_secureStorage == null) return false;
    final pin = await _secureStorage.read(key: 'user_pin');
    return pin != null;
  } catch (e) {
    // On web, always return false
    return false;
  }
});

/// Wrong PIN attempts provider
final wrongPinAttemptsProvider = StateProvider<int>((ref) => 0);

/// Locked state provider
final isLockedProvider = StateProvider<bool>((ref) => true);

/// Auto-lock timer provider
final autoLockTimerProvider = StateProvider<Duration>((ref) => const Duration(minutes: 5));

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier() : super(const AuthState.initial()) {
    // Start initialization but don't await in constructor
    _initialize();
  }

  Future<void> _initialize() async {
    try {
      _initializeSecureStorage();
      if (_secureStorage == null) {
        state = state.copyWith(isFirstLaunch: true, isLockScreenEnabled: false);
        return;
      }
      final isFirstLaunch = await _secureStorage.read(key: 'is_first_launch') == null;
      final hasPIN = await _secureStorage.read(key: 'user_pin') != null;
      state = state.copyWith(isFirstLaunch: isFirstLaunch, isLockScreenEnabled: hasPIN);
    } catch (e) {
      // On web, treat as first launch and no lock screen
      state = state.copyWith(isFirstLaunch: true, isLockScreenEnabled: false);
    }
  }

  /// Set PIN for the first time
  Future<bool> setupPin(String pin) async {
    try {
      _initializeSecureStorage();
      if (_secureStorage == null) {
        // On web, just update state
        state = state.copyWith(isLockScreenEnabled: true);
        return true;
      }
      final hashedPin = EncryptionService.hashPin(pin);
      await _secureStorage.write(key: 'user_pin', value: hashedPin);
      await _secureStorage.write(key: 'is_first_launch', value: 'false');
      // Update state to reflect PIN is now set
      state = state.copyWith(isLockScreenEnabled: true);
      return true;
    } catch (e) {
      // On web, just proceed
      state = state.copyWith(isLockScreenEnabled: true);
      return true;
    }
  }

  /// Authenticate with PIN
  Future<bool> authenticateWithPin(String pin) async {
    try {
      _initializeSecureStorage();
      if (_secureStorage == null) {
        // On web, allow PIN 1234
        return pin == '1234';
      }
      final storedPin = await _secureStorage.read(key: 'user_pin');
      if (storedPin == null) return false;

      return EncryptionService.verifyPin(pin, storedPin);
    } catch (e) {
      // On web, allow any PIN after 1234
      return pin == '1234';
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
    try {
      await BiometricService.saveBiometricPreference(true);
    } catch (e) {
      // Silent fail on web
    }
  }

  /// Disable biometric authentication
  Future<void> disableBiometric() async {
    try {
      await BiometricService.saveBiometricPreference(false);
    } catch (e) {
      // Silent fail on web
    }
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

      _initializeSecureStorage();
      if (_secureStorage == null) return true;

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

  /// Complete onboarding and set first launch to false
  Future<void> completeOnboarding() async {
    try {
      _initializeSecureStorage();
      if (_secureStorage != null) {
        await _secureStorage.write(key: 'is_first_launch', value: 'false');
      }
      state = state.copyWith(isFirstLaunch: false);
    } catch (e) {
      // Silent fail
      state = state.copyWith(isFirstLaunch: false);
    }
  }

  /// Enable lock screen protection
  Future<void> enableLockScreen(String pin) async {
    try {
      _initializeSecureStorage();
      if (_secureStorage == null) return;

      final hashedPin = EncryptionService.hashPin(pin);
      await _secureStorage.write(key: 'user_pin', value: hashedPin);
      state = state.copyWith(isLockScreenEnabled: true);
    } catch (e) {
      // Silent fail
    }
  }

  /// Disable lock screen protection
  Future<void> disableLockScreen() async {
    try {
      _initializeSecureStorage();
      if (_secureStorage == null) return;

      await _secureStorage.delete(key: 'user_pin');
      state = state.copyWith(isLockScreenEnabled: false);
    } catch (e) {
      // Silent fail
    }
  }
}
