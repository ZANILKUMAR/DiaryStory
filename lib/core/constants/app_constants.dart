/// Application constants
class AppConstants {
  // App Info
  static const String appName = 'DiaryStory';
  static const String appVersion = '1.0.0';
  static const String appDescription = 'Your Private Journal';

  // Security
  static const int pinLength = 4;
  static const int maxPinAttempts = 3;
  static const Duration autoLockDuration = Duration(minutes: 5);

  // Database
  static const String databaseName = 'diary_story.db';
  static const int databaseVersion = 1;

  // Encryption
  static const String encryptionAlgorithm = 'SHA256';
  static const String encryptionKeyPrefix = 'diary_story_key_';

  // UI
  static const double borderRadius = 12.0;
  static const double padding = 16.0;
  static const double smallPadding = 8.0;
  static const double largePadding = 24.0;

  // Limits
  static const int maxTagsPerEntry = 10;
  static const int maxTitleLength = 100;
  static const int searchDebounceMs = 500;
  static const int maxBackupSize = 100; // MB

  // Dates
  static const int maxMemoryCapsuleYears = 10;
  static const int minMemoryCapsuleDays = 1;

  // Analytics
  static const int analyticsChartDataPoints = 30;
  static const List<String> moodEmojis = [
    '😄', '😐', '😢', '😡', '😴', '😰',
    '😍', '😳', '🤗', '😎', '😌', '🤔'
  ];

  // Error Messages
  static const String errorGeneric = 'An error occurred. Please try again.';
  static const String errorNetwork = 'Network error. Check your connection.';
  static const String errorDatabase = 'Database error. Please try again.';
  static const String errorInvalidPin = 'Invalid PIN. Please try again.';
  static const String errorPinMismatch = 'PINs do not match.';
  static const String errorBiometricFailed = 'Biometric authentication failed.';
  static const String errorBackupFailed = 'Backup creation failed.';
  static const String errorRestoreFailed = 'Backup restoration failed.';

  // Success Messages
  static const String successPinSet = 'PIN set successfully.';
  static const String successPinChanged = 'PIN changed successfully.';
  static const String successEntryCreated = 'Entry created successfully.';
  static const String successEntryUpdated = 'Entry updated successfully.';
  static const String successEntryDeleted = 'Entry deleted successfully.';
  static const String successBackupCreated = 'Backup created successfully.';
  static const String successBackupRestored = 'Backup restored successfully.';

  // Default Values
  static const String defaultMood = '😊';
  static const String defaultTheme = 'light';
  static const String defaultFont = 'Poppins';
}
