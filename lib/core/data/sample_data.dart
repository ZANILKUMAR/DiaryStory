import 'package:diary_story/features/diary/data/models/mood_model.dart';
import 'package:diary_story/features/diary/domain/entities/diary_entry_entity.dart';
import 'package:uuid/uuid.dart';

/// Sample data for development and testing
class SampleData {
  static const uuid = Uuid();

  /// Get sample diary entries
  static List<DiaryEntryEntity> getSampleDiaryEntries() {
    final now = DateTime.now();
    return [
      DiaryEntryEntity(
        id: uuid.v4(),
        title: 'My First Day Using DiaryStory',
        content: 'Today I started using DiaryStory, and I\'m impressed with how secure and user-friendly it is. '
            'Being able to keep my thoughts completely private and offline is exactly what I was looking for.',
        dateTime: now,
        mood: const Mood(emoji: '😊', label: 'Happy', intensity: 8),
        tags: ['First', 'App', 'Excited'],
        isFavorite: true,
        createdAt: now,
        updatedAt: now,
      ),
      DiaryEntryEntity(
        id: uuid.v4(),
        title: 'Reflections on Growth',
        content: 'This week has been transformative. I\'ve learned so much about myself through journaling. '
            'The mood tracking feature really helps me understand my emotional patterns.',
        dateTime: now.subtract(const Duration(days: 1)),
        mood: const Mood(emoji: '🤔', label: 'Thoughtful', intensity: 7),
        tags: ['Personal', 'Growth', 'Learning'],
        isFavorite: false,
        createdAt: now.subtract(const Duration(days: 1)),
        updatedAt: now.subtract(const Duration(days: 1)),
      ),
      DiaryEntryEntity(
        id: uuid.v4(),
        title: 'Grateful for Today',
        content: 'I\'m grateful for the small moments that make life meaningful. '
            'Today I spent time with loved ones and felt truly present.',
        dateTime: now.subtract(const Duration(days: 2)),
        mood: const Mood(emoji: '🤗', label: 'Grateful', intensity: 9),
        tags: ['Gratitude', 'Family', 'Moments'],
        isFavorite: true,
        createdAt: now.subtract(const Duration(days: 2)),
        updatedAt: now.subtract(const Duration(days: 2)),
      ),
      DiaryEntryEntity(
        id: uuid.v4(),
        title: 'Challenges and Perseverance',
        content: 'Today was difficult, but I pushed through. Challenges are opportunities for growth. '
            'I\'m learning to embrace the difficulties as part of my journey.',
        dateTime: now.subtract(const Duration(days: 3)),
        mood: const Mood(emoji: '😰', label: 'Anxious', intensity: 4),
        tags: ['Challenges', 'Growth', 'Perseverance'],
        isFavorite: false,
        createdAt: now.subtract(const Duration(days: 3)),
        updatedAt: now.subtract(const Duration(days: 3)),
      ),
      DiaryEntryEntity(
        id: uuid.v4(),
        title: 'Peaceful Evening',
        content: 'The evening was calm and peaceful. I took time to meditate and reflect on the day. '
            'These quiet moments are essential for my mental well-being.',
        dateTime: now.subtract(const Duration(days: 4)),
        mood: const Mood(emoji: '😌', label: 'Calm', intensity: 8),
        tags: ['Peace', 'Meditation', 'Wellness'],
        isFavorite: false,
        createdAt: now.subtract(const Duration(days: 4)),
        updatedAt: now.subtract(const Duration(days: 4)),
      ),
    ];
  }

  /// Get sample gratitudes
  static List<String> getSampleGratitudes() {
    return [
      'My family and their unwavering support',
      'Good health and the ability to take care of myself',
      'The opportunity to learn and grow every day',
      'Friends who make me laugh and feel valued',
      'Quiet moments to reflect and be present',
      'Technology that helps me express myself',
      'The beauty of nature surrounding me',
      'The ability to pursue my passions',
    ];
  }

  /// Get all available affirmations
  static List<String> getDailyAffirmations() {
    return [
      'You are capable of amazing things.',
      'Today is full of possibilities.',
      'Your potential is limitless.',
      'You are worthy of love and respect.',
      'Your dreams matter.',
      'You are stronger than you think.',
      'Every day brings new opportunities.',
      'You deserve to be happy.',
      'Your voice matters.',
      'You are enough.',
      'You are making a difference.',
      'Your effort matters.',
      'You are becoming the best version of yourself.',
      'You have the courage to face challenges.',
      'Your past does not define your future.',
    ];
  }

  /// Get suggested tags
  static List<String> getSuggestedTags() {
    return [
      'Work',
      'Personal',
      'Health',
      'Family',
      'Friends',
      'Travel',
      'Goals',
      'Learning',
      'Hobbies',
      'Finance',
      'Relationships',
      'Achievement',
    ];
  }
}
