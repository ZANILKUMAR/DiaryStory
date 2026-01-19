/// Mood model with emoji and label
class Mood {
  final String emoji;
  final String label;
  final int intensity; // 1-10 scale

  const Mood({
    required this.emoji,
    required this.label,
    this.intensity = 5,
  });

  factory Mood.fromJson(Map<String, dynamic> json) {
    return Mood(
      emoji: json['emoji'] as String,
      label: json['label'] as String,
      intensity: json['intensity'] as int? ?? 5,
    );
  }
  
  Map<String, dynamic> toJson() => {
    'emoji': emoji,
    'label': label,
    'intensity': intensity,
  };

  @override
  String toString() => '$emoji $label';
}

/// Predefined moods for quick selection
class MoodPresets {
  static const List<Mood> all = [
    Mood(emoji: '😄', label: 'Happy', intensity: 9),
    Mood(emoji: '😐', label: 'Neutral', intensity: 5),
    Mood(emoji: '😢', label: 'Sad', intensity: 3),
    Mood(emoji: '😡', label: 'Angry', intensity: 2),
    Mood(emoji: '😴', label: 'Tired', intensity: 4),
    Mood(emoji: '😰', label: 'Anxious', intensity: 3),
    Mood(emoji: '😍', label: 'In Love', intensity: 10),
    Mood(emoji: '😳', label: 'Surprised', intensity: 7),
    Mood(emoji: '🤗', label: 'Grateful', intensity: 8),
    Mood(emoji: '😎', label: 'Confident', intensity: 8),
    Mood(emoji: '😌', label: 'Calm', intensity: 7),
    Mood(emoji: '🤔', label: 'Thoughtful', intensity: 6),
  ];

  static Mood getMoodByLabel(String label) {
    return all.firstWhere(
      (mood) => mood.label.toLowerCase() == label.toLowerCase(),
      orElse: () => all.first,
    );
  }
}
