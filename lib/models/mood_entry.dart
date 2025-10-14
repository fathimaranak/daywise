class MoodEntry {
  final String id;
  final String moodType;
  final DateTime date;
  final String? note;
  final int intensity;
  final List<String> tags;
  final String? diaryEntry;
  final String? title;

  MoodEntry({
    required this.id,
    required this.moodType,
    required this.date,
    this.note,
    this.intensity = 3,
    this.tags = const [],
    this.diaryEntry,
    this.title,
  });

  bool get hasDiaryEntry => diaryEntry != null && diaryEntry!.isNotEmpty;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'moodType': moodType,
      'date': date.millisecondsSinceEpoch,
      'note': note ?? '',
      'intensity': intensity,
      'tags': tags,
      'diaryEntry': diaryEntry ?? '',
      'title': title ?? '',
    };
  }

  factory MoodEntry.fromMap(Map<String, dynamic> map) {
    return MoodEntry(
      id: map['id'] as String,
      moodType: map['moodType'] as String,
      date: DateTime.fromMillisecondsSinceEpoch(map['date'] as int),
      note: map['note'] is String ? (map['note'] as String).isEmpty ? null : map['note'] as String : null,
      intensity: map['intensity'] as int,
      tags: List<String>.from(map['tags'] as List? ?? []),
      diaryEntry: map['diaryEntry'] is String ? (map['diaryEntry'] as String).isEmpty ? null : map['diaryEntry'] as String : null,
      title: map['title'] is String ? (map['title'] as String).isEmpty ? null : map['title'] as String : null,
    );
  }
}

class MoodTypes {
  static const Map<String, Map<String, dynamic>> moods = {
    'happy': {'emoji': '😊', 'color': 0xFF4CAF50, 'value': 5},
    'calm': {'emoji': '😌', 'color': 0xFF9C27B0, 'value': 4},
    'energetic': {'emoji': '💪', 'color': 0xFFFFC107, 'value': 4},
    'tired': {'emoji': '😴', 'color': 0xFF795548, 'value': 2},
    'stressed': {'emoji': '😫', 'color': 0xFFFF9800, 'value': 2},
    'sad': {'emoji': '😢', 'color': 0xFF2196F3, 'value': 1},
    'angry': {'emoji': '😠', 'color': 0xFFF44336, 'value': 1},
  };
}