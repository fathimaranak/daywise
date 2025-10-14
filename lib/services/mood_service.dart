import 'package:hive/hive.dart';
import '../models/mood_entry.dart';

class MoodService {
  late Box<MoodEntry> _moodBox;

  Future<void> init() async {
    _moodBox = Hive.box<MoodEntry>('moodsBox');
  }

  Future<List<MoodEntry>> getMoods() async {
    await init();
    final moods = _moodBox.values.toList();
    print('💾 SERVICE: Retrieved ${moods.length} moods from Hive');
    return moods;
  }

  Future<void> addMood(MoodEntry mood) async {
    await init();
    await _moodBox.put(mood.id, mood);
    print('💾 SERVICE: Added mood to Hive - ID: ${mood.id}');
    
    // Verify the write
    final retrieved = _moodBox.get(mood.id);
    print('🔍 SERVICE: Verification - Retrieved diary: ${retrieved?.diaryEntry != null ? "EXISTS" : "NULL"}');
  }

  // ADD THIS METHOD to MoodService
  Future<void> updateMood(MoodEntry mood) async {
    await init();
    await _moodBox.put(mood.id, mood);
    print('💾 SERVICE: Updated mood in Hive - ID: ${mood.id}');
    
    // Verify the update
    final retrieved = _moodBox.get(mood.id);
    print('🔍 SERVICE: Verification - Updated diary: ${retrieved?.diaryEntry != null ? "EXISTS" : "NULL"}');
  }

  Future<void> deleteMood(String id) async {
    await init();
    await _moodBox.delete(id);
    print('💾 SERVICE: Deleted mood from Hive - ID: $id');
  }

  Future<List<MoodEntry>> getMoodsForDate(DateTime date) async {
    await init();
    final moods = _moodBox.values.where((mood) =>
      mood.date.year == date.year &&
      mood.date.month == date.month &&
      mood.date.day == date.day
    ).toList();
    
    print('💾 SERVICE: Found ${moods.length} moods for date ${date.toString()}');
    return moods;
  }
}