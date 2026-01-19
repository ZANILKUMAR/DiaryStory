import 'package:test/test.dart';
import 'package:diary_story/features/diary/data/models/mood_model.dart';

void main() {
  group('Mood', () {
    test('should create mood instance correctly', () {
      const mood = Mood(emoji: '😊', label: 'Happy', intensity: 8);
      
      expect(mood.emoji, '😊');
      expect(mood.label, 'Happy');
      expect(mood.intensity, 8);
    });

    test('should have default intensity of 5', () {
      const mood = Mood(emoji: '😊', label: 'Happy');
      
      expect(mood.intensity, 5);
    });

    test('should convert to string correctly', () {
      const mood = Mood(emoji: '😊', label: 'Happy');
      
      expect(mood.toString(), '😊 Happy');
    });

    test('should serialize to JSON', () {
      const mood = Mood(emoji: '😊', label: 'Happy', intensity: 8);
      final json = mood.toJson();
      
      expect(json['emoji'], '😊');
      expect(json['label'], 'Happy');
      expect(json['intensity'], 8);
    });

    test('should deserialize from JSON', () {
      const json = {
        'emoji': '😢',
        'label': 'Sad',
        'intensity': 3,
      };
      final mood = Mood.fromJson(json);
      
      expect(mood.emoji, '😢');
      expect(mood.label, 'Sad');
      expect(mood.intensity, 3);
    });
  });

  group('MoodPresets', () {
    test('should have all moods available', () {
      expect(MoodPresets.all.length, 12);
    });

    test('should get mood by label', () {
      final mood = MoodPresets.getMoodByLabel('Happy');
      
      expect(mood.label, 'Happy');
      expect(mood.emoji, '😄');
    });

    test('should be case-insensitive when getting by label', () {
      final mood1 = MoodPresets.getMoodByLabel('happy');
      final mood2 = MoodPresets.getMoodByLabel('HAPPY');
      
      expect(mood1.label, mood2.label);
    });

    test('should return first mood for invalid label', () {
      final mood = MoodPresets.getMoodByLabel('InvalidMood');
      
      expect(mood, MoodPresets.all.first);
    });
  });
}
