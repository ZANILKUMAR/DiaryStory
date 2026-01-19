import 'package:diary_story/features/diary/data/models/mood_model.dart';

/// Diary entry entity
class DiaryEntryEntity {
  final String id;
  final String title;
  final String content; // Rich text JSON
  final DateTime dateTime;
  final Mood mood;
  final List<String> tags;
  final bool isFavorite;
  final bool isDeleted;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? encryptionKey;

  const DiaryEntryEntity({
    required this.id,
    required this.title,
    required this.content,
    required this.dateTime,
    required this.mood,
    this.tags = const [],
    this.isFavorite = false,
    this.isDeleted = false,
    required this.createdAt,
    required this.updatedAt,
    this.encryptionKey,
  });

  DiaryEntryEntity copyWith({
    String? id,
    String? title,
    String? content,
    DateTime? dateTime,
    Mood? mood,
    List<String>? tags,
    bool? isFavorite,
    bool? isDeleted,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? encryptionKey,
  }) {
    return DiaryEntryEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      dateTime: dateTime ?? this.dateTime,
      mood: mood ?? this.mood,
      tags: tags ?? this.tags,
      isFavorite: isFavorite ?? this.isFavorite,
      isDeleted: isDeleted ?? this.isDeleted,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      encryptionKey: encryptionKey ?? this.encryptionKey,
    );
  }

  @override
  String toString() => 'DiaryEntry(id: $id, title: $title, mood: $mood)';
}
