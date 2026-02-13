import 'package:drift/drift.dart';
import 'package:drift/web.dart';

part 'database.g.dart';

class DiaryEntries extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get content => text()();
  DateTimeColumn get entryDateTime => dateTime()();
  TextColumn get mood => text()();
  TextColumn get tags => text()();
  BoolColumn get isFavorite => boolean().withDefault(const Constant(false))();
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  TextColumn get encryptionKey => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class MoodAnalytics extends Table {
  TextColumn get id => text()();
  DateTimeColumn get date => dateTime()();
  TextColumn get mood => text()();
  IntColumn get intensity => integer()();
  TextColumn get notes => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class GratitudeEntries extends Table {
  TextColumn get id => text()();
  DateTimeColumn get date => dateTime()();
  TextColumn get gratitudes => text()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class MemoryCapsules extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get content => text()();
  DateTimeColumn get writeDate => dateTime()();
  DateTimeColumn get openDate => dateTime()();
  BoolColumn get isOpened => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class UserSettings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

@DriftDatabase(tables: [
  DiaryEntries,
  MoodAnalytics,
  GratitudeEntries,
  MemoryCapsules,
  UserSettings,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onUpgrade: (m, from, to) async {},
    );
  }

  // Diary Entry methods
  Future<List<DiaryEntry>> getAllDiaryEntries() async {
    try {
      return await (select(diaryEntries)
        ..orderBy([(t) => OrderingTerm.desc(t.entryDateTime)]))
        .get();
    } catch (e) {
      return [];
    }
  }
  
  Future<List<DiaryEntry>> getDiaryEntriesForDate(DateTime date) async {
    try {
      final startOfDay = DateTime(date.year, date.month, date.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));
      return await (select(diaryEntries)
        ..where((t) => t.entryDateTime.isBiggerOrEqualValue(startOfDay) & t.entryDateTime.isSmallerThanValue(endOfDay)))
        .get();
    } catch (e) {
      return [];
    }
  }
  
  Future<List<DiaryEntry>> searchDiaryEntries(String query) async {
    try {
      return await (select(diaryEntries)..where((t) => t.title.contains(query) | t.content.contains(query))).get();
    } catch (e) {
      return [];
    }
  }
  
  Future<int> insertDiaryEntry(DiaryEntriesCompanion entry) async {
    try {
      return await into(diaryEntries).insert(entry);
    } catch (e) {
      throw Exception('Failed to insert diary entry: $e');
    }
  }

  // Mood Analytics methods
  Future<List<MoodAnalytic>> getMoodAnalyticsForPeriod(DateTime start, DateTime end) {
    return (select(moodAnalytics)
      ..where((t) => t.date.isBiggerOrEqualValue(start) & t.date.isSmallerThanValue(end)))
      .get();
  }

  // Gratitude methods
  Future<List<GratitudeEntry>> getGratitudeEntries() => select(gratitudeEntries).get();

  Future<int> insertGratitudeEntry(GratitudeEntriesCompanion entry) async {
    try {
      return await into(gratitudeEntries).insert(entry);
    } catch (e) {
      throw Exception('Failed to insert gratitude entry: $e');
    }
  }

  // Memory Capsule methods
  Future<List<MemoryCapsule>> getUnopenedMemoryCapsules() {
    return (select(memoryCapsules)..where((t) => t.isOpened.equals(false))).get();
  }

  Future<List<MemoryCapsule>> getAllMemoryCapsules() {
    return select(memoryCapsules).get();
  }

  Future<int> insertMemoryCapsule(MemoryCapsulesCompanion capsule) async {
    try {
      return await into(memoryCapsules).insert(capsule);
    } catch (e) {
      throw Exception('Failed to insert memory capsule: $e');
    }
  }

  Future<void> openMemoryCapsule(String id) async {
    await (update(memoryCapsules)..where((t) => t.id.equals(id)))
      .write(const MemoryCapsulesCompanion(isOpened: Value(true)));
  }

  // Delete diary entry
  Future<int> deleteDiaryEntry(String id) async {
    return await (delete(diaryEntries)..where((t) => t.id.equals(id))).go();
  }

  // Update diary entry
  Future<bool> updateDiaryEntry(DiaryEntriesCompanion entry) async {
    try {
      await (update(diaryEntries)..where((t) => t.id.equals(entry.id.value)))
        .write(entry);
      return true;
    } catch (e) {
      return false;
    }
  }

  // Settings methods
  Future<String?> getSetting(String key) async {
    final result = await (select(userSettings)..where((t) => t.key.equals(key))).getSingleOrNull();
    return result?.value;
  }
  
  Future<void> saveSetting(String key, String value) async {
    await into(userSettings).insertOnConflictUpdate(
      UserSettingsCompanion(
        key: Value(key),
        value: Value(value),
      ),
    );
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    return WebDatabase('diary_story_db');
  });
}
