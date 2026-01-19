// Web stub for database - provides mock implementation for web platform

/// Mock AppDatabase for web platform
class AppDatabase {
  static final AppDatabase _instance = AppDatabase._();

  factory AppDatabase() {
    return _instance;
  }

  AppDatabase._();

  // Mock table accessors
  get diaryEntries => _DiaryEntriesTable();
  get moodAnalytics => _MoodAnalyticsTable();
  get gratitudeEntries => _GratitudeEntriesTable();
  get memoryCapsules => _MemoryCapsulesTable();
  get userSettings => _UserSettingsTable();
}

class _DiaryEntriesTable {
  Future<List> get() async => [];
}

class _MoodAnalyticsTable {
  Future<List> get() async => [];
}

class _GratitudeEntriesTable {
  Future<List> get() async => [];
}

class _MemoryCapsulesTable {
  Future<List> get() async => [];
}

class _UserSettingsTable {
  Future<List> get() async => [];
}
