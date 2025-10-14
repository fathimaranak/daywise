import 'package:flutter/material.dart';
import '../../models/mood_entry.dart';

class MoodCalendarWidget extends StatelessWidget {
  final List<MoodEntry> moods;
  final DateTime selectedDate;
  final Function(DateTime) onDateSelected;

  const MoodCalendarWidget({
    super.key,
    required this.moods,
    required this.selectedDate,
    required this.onDateSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 350, // Fixed height to ensure scrolling works
      padding: const EdgeInsets.all(8.0),
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Month header
              _buildMonthHeader(),
              const SizedBox(height: 16),
              
              // Weekday headers
              _buildWeekdayHeaders(),
              const SizedBox(height: 8),
              
              // Calendar - FIXED: Scrollable with fixed height
              Expanded(
                child: SingleChildScrollView(
                  child: _buildCalendarContent(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMonthHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          '${_getMonthName(selectedDate.month)} ${selectedDate.year}',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        Row(
          children: [
            IconButton(
              icon: const Icon(Icons.chevron_left),
              onPressed: () => onDateSelected(DateTime(selectedDate.year, selectedDate.month - 1)),
            ),
            IconButton(
              icon: const Icon(Icons.chevron_right),
              onPressed: () => onDateSelected(DateTime(selectedDate.year, selectedDate.month + 1)),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildWeekdayHeaders() {
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return Row(
      children: weekdays.map((day) {
        return Expanded(
          child: Text(
            day,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.grey,
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildCalendarContent(BuildContext context) {
    final monthMoods = _getMoodsForMonth(selectedDate);
    final firstDay = DateTime(selectedDate.year, selectedDate.month, 1);
    final lastDay = DateTime(selectedDate.year, selectedDate.month + 1, 0);
    final startingWeekday = firstDay.weekday == 7 ? 0 : firstDay.weekday - 1;
    final totalDays = lastDay.day;
    final weeks = ((totalDays + startingWeekday) / 7).ceil();

    return Column(
      children: List.generate(weeks, (weekIndex) {
        return Container(
          height: 50,
          margin: const EdgeInsets.only(bottom: 4),
          child: Row(
            children: List.generate(7, (dayIndex) {
              final cellIndex = weekIndex * 7 + dayIndex;
              final dayNumber = cellIndex - startingWeekday + 1;
              
              if (dayNumber < 1 || dayNumber > totalDays) {
                return Expanded(child: Container());
              }

              final moodEntry = monthMoods[dayNumber];
              final isToday = _isToday(selectedDate.year, selectedDate.month, dayNumber);
              final primaryColor = Theme.of(context).primaryColor;

              return Expanded(
                child: GestureDetector(
                  onTap: () => onDateSelected(DateTime(selectedDate.year, selectedDate.month, dayNumber)),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    decoration: BoxDecoration(
                      color: _getDayColor(moodEntry, isToday, primaryColor),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isToday ? primaryColor : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '$dayNumber',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                              color: isToday ? primaryColor : Colors.black87,
                            ),
                          ),
                          if (moodEntry != null)
                            Text(
                              MoodTypes.moods[moodEntry.moodType]!['emoji'],
                              style: const TextStyle(fontSize: 12),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        );
      }),
    );
  }

  Color _getDayColor(MoodEntry? moodEntry, bool isToday, Color primaryColor) {
    if (moodEntry != null) {
      return Color(MoodTypes.moods[moodEntry.moodType]!['color']).withOpacity(0.2);
    } else if (isToday) {
      return primaryColor.withOpacity(0.1);
    } else {
      return Colors.grey[100]!;
    }
  }

  Map<int, MoodEntry?> _getMoodsForMonth(DateTime month) {
    final Map<int, MoodEntry?> monthMoods = {};
    for (final mood in moods) {
      if (mood.date.year == month.year && mood.date.month == month.month) {
        monthMoods[mood.date.day] = mood;
      }
    }
    return monthMoods;
  }

  bool _isToday(int year, int month, int day) {
    final now = DateTime.now();
    return now.year == year && now.month == month && now.day == day;
  }

  String _getMonthName(int month) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return months[month - 1];
  }
}