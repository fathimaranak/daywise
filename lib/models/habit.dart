import 'package:flutter/material.dart';

class Habit {
  final String id;
  String name;
  String description;
  List<int> frequency;
  int currentStreak;
  int longestStreak;
  Map<String, bool> completionHistory;
  DateTime createdAt;
  int colorValue;

  // Main constructor for UI (uses Color)
  Habit({
    required this.id,
    required this.name,
    this.description = '',
    required this.frequency,
    this.currentStreak = 0,
    this.longestStreak = 0,
    Map<String, bool>? completionHistory,
    DateTime? createdAt,
    required Color color,
  })  : completionHistory = completionHistory ?? {},
        createdAt = createdAt ?? DateTime.now(),
        colorValue = color.value;

  // Alternative constructor for Hive adapter (uses colorValue directly)
  Habit.fromHive({
    required this.id,
    required this.name,
    this.description = '',
    required this.frequency,
    required this.colorValue,
    this.currentStreak = 0,
    this.longestStreak = 0,
    Map<String, bool>? completionHistory,
    DateTime? createdAt,
  })  : completionHistory = completionHistory ?? {},
        createdAt = createdAt ?? DateTime.now();

  Color get color => Color(colorValue);

  set color(Color color) {
    colorValue = color.value;
  }

  bool isCompletedToday() {
    final today = _formatDate(DateTime.now());
    return completionHistory[today] ?? false;
  }

  void markComplete(bool completed) {
    final today = _formatDate(DateTime.now());
    final wasCompleted = completionHistory[today] ?? false;
    completionHistory[today] = completed;
    
    if (completed && !wasCompleted) {
      currentStreak++;
      if (currentStreak > longestStreak) {
        longestStreak = currentStreak;
      }
    } else if (!completed && wasCompleted) {
      currentStreak = 0;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  double getWeeklyCompletion() {
    final weekStart = DateTime.now().subtract(const Duration(days: 7));
    int completedDays = 0;
    
    completionHistory.forEach((dateString, isCompleted) {
      final date = _parseDate(dateString);
      if (date.isAfter(weekStart) && isCompleted) {
        completedDays++;
      }
    });
    
    return completedDays / 7;
  }

  DateTime _parseDate(String dateString) {
    final parts = dateString.split('-');
    return DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  }
}