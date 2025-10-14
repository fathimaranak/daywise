import 'package:flutter/material.dart';
import '../models/habit.dart';
import '../services/habit_service.dart';
import '../services/notification_service.dart';

class HabitProvider with ChangeNotifier {
  final HabitService _habitService = HabitService();
  final NotificationService _notificationService = NotificationService();
  List<Habit> _habits = [];
  bool _isLoading = false;

  List<Habit> get habits => _habits;
  bool get isLoading => _isLoading;

  HabitProvider() {
    _loadHabits();
  }

  Future<void> _loadHabits() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _habitService.init();
      _habits = _habitService.getHabits();
      print('✅ Loaded ${_habits.length} habits from Hive');
    } catch (e) {
      print('❌ Error loading habits: $e');
      _habits = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addHabit(Habit habit) async {
    await _habitService.addHabit(habit);
    _habits = _habitService.getHabits();
    notifyListeners();
  }

  Future<void> updateHabit(Habit habit) async {
    await _habitService.updateHabit(habit);
    _habits = _habitService.getHabits();
    notifyListeners();
  }

  Future<void> deleteHabit(String id) async {
    await _habitService.deleteHabit(id);
    _habits = _habitService.getHabits();
    notifyListeners();
  }

  Future<void> toggleHabitCompletion(String habitId, bool completed) async {
    final habit = _habits.firstWhere((h) => h.id == habitId);
    habit.markComplete(completed);
    await updateHabit(habit);
  }

  List<Habit> getTodayHabits() {
    if (_habits.isEmpty) return [];
    
    final today = DateTime.now().weekday - 1;
    return _habits.where((habit) => 
      habit.frequency.isNotEmpty && 
      habit.frequency.contains(today)
    ).toList();
  }

  void checkAndNotifyIncompleteHabits() {
    debugPrint('=== CHECKING INCOMPLETE HABITS ===');
    final todayHabits = getTodayHabits();
    final incompleteHabits = todayHabits.where((habit) => !habit.isCompletedToday()).toList();
    
    if (incompleteHabits.isNotEmpty) {
      final eveningTime = TimeOfDay(hour: 20, minute: 0);
      
      for (final habit in incompleteHabits) {
        debugPrint('Scheduling notification for: "${habit.name}"');
        _notificationService.scheduleHabitNotification(
          id: habit.id.hashCode,
          title: 'Habit Reminder',
          body: 'You haven\'t completed "${habit.name}" today!',
          time: eveningTime,
        );
      }
    } else {
      debugPrint('No incomplete habits found');
    }
  }
}