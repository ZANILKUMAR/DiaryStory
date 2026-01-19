import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart';
import 'package:diary_story/config/database.dart';
import 'package:diary_story/core/providers/app_providers.dart';
import 'package:uuid/uuid.dart';
import 'dart:convert';
import 'package:diary_story/features/diary/data/models/mood_model.dart';

/// Diary entries provider
final diaryEntriesProvider = FutureProvider.autoDispose<List<DiaryEntry>>((ref) async {
  final database = ref.watch(appDatabaseProvider);
  return database.getAllDiaryEntries();
});

/// Diary entry by date provider
final diaryEntriesByDateProvider = FutureProvider.autoDispose.family<List<DiaryEntry>, DateTime>((ref, date) async {
  final database = ref.watch(appDatabaseProvider);
  return database.getDiaryEntriesForDate(date);
});

/// Search diary entries provider
final searchDiaryEntriesProvider = FutureProvider.autoDispose.family<List<DiaryEntry>, String>((ref, query) async {
  final database = ref.watch(appDatabaseProvider);
  return database.searchDiaryEntries(query);
});

/// Mood analytics provider
final moodAnalyticsProvider = FutureProvider.autoDispose.family<List<MoodAnalytic>, DateRange>((ref, dateRange) async {
  final database = ref.watch(appDatabaseProvider);
  return database.getMoodAnalyticsForPeriod(dateRange.start, dateRange.end);
});

/// Gratitude entries provider
final gratitudeEntriesProvider = FutureProvider.autoDispose<List<GratitudeEntry>>((ref) async {
  final database = ref.watch(appDatabaseProvider);
  return database.getGratitudeEntries();
});

/// Memory capsules provider
final memoryCapsuleProvider = FutureProvider.autoDispose<List<MemoryCapsule>>((ref) async {
  final database = ref.watch(appDatabaseProvider);
  return database.getUnopenedMemoryCapsules();
});

/// New diary entry provider
final newDiaryEntryProvider = StateProvider((ref) {
  return NewDiaryEntryState();
});

/// Create diary entry function
Future<void> createDiaryEntry(WidgetRef ref, DiaryEntryData data) async {
  final database = ref.read(appDatabaseProvider);
  final entry = DiaryEntriesCompanion(
    id: Value(const Uuid().v4()),
    title: Value(data.title),
    content: Value(data.content),
    entryDateTime: Value(data.dateTime),
    mood: Value(jsonEncode(data.mood.toJson())),
    tags: Value(jsonEncode(data.tags)),
    isFavorite: Value(data.isFavorite),
    createdAt: Value(DateTime.now()),
    updatedAt: Value(DateTime.now()),
    encryptionKey: const Value.absent(),
  );

  await database.insertDiaryEntry(entry);
  ref.invalidate(diaryEntriesProvider);
}

class DateRange {
  final DateTime start;
  final DateTime end;

  DateRange({required this.start, required this.end});
}

class NewDiaryEntryState {
  final String title;
  final String content;
  final Mood mood;
  final List<String> tags;
  final bool isFavorite;

  NewDiaryEntryState({
    this.title = '',
    this.content = '',
    this.mood = const Mood(emoji: '😊', label: 'Good'),
    this.tags = const [],
    this.isFavorite = false,
  });

  NewDiaryEntryState copyWith({
    String? title,
    String? content,
    Mood? mood,
    List<String>? tags,
    bool? isFavorite,
  }) {
    return NewDiaryEntryState(
      title: title ?? this.title,
      content: content ?? this.content,
      mood: mood ?? this.mood,
      tags: tags ?? this.tags,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}

class DiaryEntryData {
  final String title;
  final String content;
  final DateTime dateTime;
  final Mood mood;
  final List<String> tags;
  final bool isFavorite;

  DiaryEntryData({
    required this.title,
    required this.content,
    required this.dateTime,
    required this.mood,
    this.tags = const [],
    this.isFavorite = false,
  });
}
