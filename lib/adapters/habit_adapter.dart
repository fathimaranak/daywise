import 'package:hive/hive.dart';
import '../models/habit.dart';

class HabitAdapter extends TypeAdapter<Habit> {
  @override
  final int typeId = 1;

  @override
  Habit read(BinaryReader reader) {
    final id = reader.readString();
    final name = reader.readString();
    final description = reader.readString();
    final frequency = (reader.readList() as List).cast<int>().toList();
    final colorValue = reader.readInt();
    final currentStreak = reader.readInt();
    final longestStreak = reader.readInt();
    
    final completionHistoryLength = reader.readInt();
    final completionHistory = <String, bool>{};
    for (var i = 0; i < completionHistoryLength; i++) {
      final key = reader.readString();
      final value = reader.readBool();
      completionHistory[key] = value;
    }
    
    final createdAt = DateTime.fromMillisecondsSinceEpoch(reader.readInt());
    
    // Use the fromHive constructor that accepts colorValue directly
    final habit = Habit.fromHive(
      id: id,
      name: name,
      description: description,
      frequency: frequency,
      colorValue: colorValue,
      currentStreak: currentStreak,
      longestStreak: longestStreak,
      completionHistory: completionHistory,
      createdAt: createdAt,
    );
    
    return habit;
  }

  @override
  void write(BinaryWriter writer, Habit obj) {
    writer.writeString(obj.id);
    writer.writeString(obj.name);
    writer.writeString(obj.description);
    writer.writeList(obj.frequency);
    writer.writeInt(obj.colorValue);
    writer.writeInt(obj.currentStreak);
    writer.writeInt(obj.longestStreak);
    
    writer.writeInt(obj.completionHistory.length);
    obj.completionHistory.forEach((key, value) {
      writer.writeString(key);
      writer.writeBool(value);
    });
    
    writer.writeInt(obj.createdAt.millisecondsSinceEpoch);
  }
}