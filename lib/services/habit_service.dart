import 'package:hive_flutter/hive_flutter.dart';
import '../models/habit.dart';
import '../adapters/habit_adapter.dart';

class HabitService {
  static final HabitService _instance = HabitService._internal();
  factory HabitService() => _instance;
  HabitService._internal();

  late Box<Habit> _habitsBox;

  Future<void> init() async {
    try {
      if (!Hive.isAdapterRegistered(1)) {
        Hive.registerAdapter(HabitAdapter());
        print('✅ Manual HabitAdapter registered');
      }
      
      _habitsBox = await Hive.openBox<Habit>('habitsBox');
      print('💾 Hive box initialized with ${_habitsBox.length} habits');
      
    } catch (e) {
      print('❌ Error initializing HabitService: $e');
      rethrow;
    }
  }

  List<Habit> getHabits() {
    final habits = _habitsBox.values.toList();
    print('💾 Retrieved ${habits.length} habits from storage');
    return habits;
  }

  Future<void> addHabit(Habit habit) async {
    try {
      await _habitsBox.put(habit.id, habit);
      print('💾 Saved habit: "${habit.name}" with ID: ${habit.id}');
    } catch (e) {
      print('❌ Error saving habit: $e');
      rethrow;
    }
  }

  Future<void> updateHabit(Habit habit) async {
    await _habitsBox.put(habit.id, habit);
    print('💾 Updated habit: "${habit.name}"');
  }

  Future<void> deleteHabit(String id) async {
    await _habitsBox.delete(id);
    print('🗑️ Deleted habit with id: $id');
  }

  Habit? getHabit(String id) {
    return _habitsBox.get(id);
  }
}