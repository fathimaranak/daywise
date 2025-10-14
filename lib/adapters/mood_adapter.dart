import 'package:hive/hive.dart';
import '../models/mood_entry.dart';

class MoodAdapter extends TypeAdapter<MoodEntry> {
  @override
  final int typeId = 2;

  @override
  MoodEntry read(BinaryReader reader) {
    try {
      final map = reader.readMap().map<String, dynamic>((key, value) => 
        MapEntry(key as String, value)
      );
      return MoodEntry.fromMap(map);
    } catch (e) {
      // If reading fails, return a default mood entry
      return MoodEntry(
        id: 'default',
        moodType: 'calm',
        date: DateTime.now(),
      );
    }
  }

  @override
  void write(BinaryWriter writer, MoodEntry obj) {
    writer.writeMap(obj.toMap());
  }
}