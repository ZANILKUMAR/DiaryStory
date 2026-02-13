import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart';
import 'dart:async';
import 'package:diary_story/config/database.dart';
import 'package:diary_story/core/providers/app_providers.dart';
import 'package:diary_story/core/utils/logger.dart';
import 'package:uuid/uuid.dart';
import 'dart:convert';
import 'package:diary_story/features/diary/data/models/mood_model.dart';

/// Diary entries provider
final diaryEntriesProvider = FutureProvider.autoDispose<List<DiaryEntry>>((ref) async {
  final database = ref.watch(appDatabaseProvider);
  try {
    final entries = await database.getAllDiaryEntries().timeout(
      const Duration(seconds: 2),
      onTimeout: () => [],
    );
    return entries;
  } catch (e) {
    return [];
  }
});

/// Diary entry by date provider
final diaryEntriesByDateProvider = FutureProvider.autoDispose.family<List<DiaryEntry>, DateTime>((ref, date) async {
  final database = ref.watch(appDatabaseProvider);
  try {
    final entries = await database.getDiaryEntriesForDate(date).timeout(
      const Duration(seconds: 2),
      onTimeout: () => [],
    );
    return entries;
  } catch (e) {
    // On web or if database fails, return empty list immediately
    return [];
  }
});

/// Search diary entries provider
final searchDiaryEntriesProvider = FutureProvider.autoDispose.family<List<DiaryEntry>, String>((ref, query) async {
  final database = ref.watch(appDatabaseProvider);
  try {
    final entries = await database.searchDiaryEntries(query).timeout(
      const Duration(seconds: 2),
      onTimeout: () => [],
    );
    return entries;
  } catch (e) {
    return [];
  }
});

/// Simple mood analytic data derived from diary entries
class MoodAnalyticData {
  final String mood;
  final int intensity;
  final DateTime date;

  MoodAnalyticData({required this.mood, required this.intensity, required this.date});
}

/// Mood analytics provider — derives data from diary entries
final moodAnalyticsProvider = FutureProvider.autoDispose.family<List<MoodAnalyticData>, DateRange>((ref, dateRange) async {
  final database = ref.watch(appDatabaseProvider);
  try {
    final entries = await database.getAllDiaryEntries().timeout(
      const Duration(seconds: 2),
      onTimeout: () => <DiaryEntry>[],
    );

    // Filter entries within the date range and map to mood analytics
    final analytics = entries
        .where((e) =>
            !e.entryDateTime.isBefore(dateRange.start) &&
            e.entryDateTime.isBefore(dateRange.end.add(const Duration(days: 1))))
        .map((e) {
      final preset = MoodPresets.getMoodByLabel(e.mood);
      return MoodAnalyticData(
        mood: e.mood,
        intensity: preset.intensity,
        date: e.entryDateTime,
      );
    }).toList();

    return analytics;
  } catch (e) {
    return [];
  }
});

/// Gratitude entries provider
final gratitudeEntriesProvider = FutureProvider.autoDispose<List<GratitudeEntry>>((ref) async {
  final database = ref.watch(appDatabaseProvider);
  try {
    final entries = await database.getGratitudeEntries().timeout(
      const Duration(seconds: 2),
      onTimeout: () => [],
    );
    return entries;
  } catch (e) {
    return [];
  }
});

/// Memory capsules provider
final memoryCapsuleProvider = FutureProvider.autoDispose<List<MemoryCapsule>>((ref) async {
  final database = ref.watch(appDatabaseProvider);
  try {
    final capsules = await database.getUnopenedMemoryCapsules().timeout(
      const Duration(seconds: 2),
      onTimeout: () => [],
    );
    return capsules;
  } catch (e) {
    return [];
  }
});

/// New diary entry provider
final newDiaryEntryProvider = StateProvider((ref) {
  return NewDiaryEntryState();
});

/// Result of create diary entry operation
class CreateDiaryEntryResult {
  final bool success;
  final String? errorMessage;

  CreateDiaryEntryResult({required this.success, this.errorMessage});
}

/// Create diary entry function
Future<CreateDiaryEntryResult> createDiaryEntry(WidgetRef ref, DiaryEntryData data) async {
  try {
    final database = ref.read(appDatabaseProvider);
    
    // Ensure mood is stored as just the label string for simplicity
    final moodLabel = data.mood.label;
    
    final entry = DiaryEntriesCompanion(
      id: Value(const Uuid().v4()),
      title: Value(data.title),
      content: Value(data.content),
      entryDateTime: Value(data.dateTime),
      mood: Value(moodLabel),
      tags: Value(jsonEncode(data.tags)),
      isFavorite: Value(data.isFavorite),
      createdAt: Value(DateTime.now()),
      updatedAt: Value(DateTime.now()),
      encryptionKey: const Value.absent(),
    );

    await database.insertDiaryEntry(entry).timeout(
      const Duration(seconds: 2),
      onTimeout: () => throw TimeoutException('Insert operation timed out', null),
    );
    
    // Invalidate both providers to refresh data
    ref.invalidate(diaryEntriesProvider);
    ref.invalidate(diaryEntriesByDateProvider);
    
    return CreateDiaryEntryResult(success: true);
  } catch (e, stackTrace) {
    AppLogger.error('Error creating diary entry: $e', error: e, stackTrace: stackTrace);
    return CreateDiaryEntryResult(success: false, errorMessage: e.toString());
  }
}

class DateRange {
  final DateTime start;
  final DateTime end;

  DateRange({required this.start, required this.end});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DateRange &&
          other.start == start &&
          other.end == end;

  @override
  int get hashCode => start.hashCode ^ end.hashCode;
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
