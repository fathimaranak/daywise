import 'package:flutter/material.dart';
import '../../models/mood_entry.dart';

class MoodChartsWidget extends StatelessWidget {
  final List<MoodEntry> moods;

  const MoodChartsWidget({super.key, required this.moods});

  @override
  Widget build(BuildContext context) {
    final weeklyData = _getWeeklyData();
    final monthlyData = _getMonthlyData();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildMoodDistribution(monthlyData),
          const SizedBox(height: 20),
          _buildWeeklyTrend(weeklyData),
          const SizedBox(height: 20),
          _buildMoodInsights(monthlyData),
        ],
      ),
    );
  }

  Widget _buildMoodDistribution(Map<String, int> monthlyData) {
    final total = monthlyData.values.fold(0, (sum, count) => sum + count);
    
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.pie_chart_outline, size: 20, color: Colors.blueGrey),
                SizedBox(width: 8),
                Text(
                  'Mood Distribution This Month',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...monthlyData.entries.map((entry) {
              final percentage = total > 0 ? (entry.value / total * 100) : 0;
              final moodData = MoodTypes.moods[entry.key]!;
              
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Text(moodData['emoji'], style: const TextStyle(fontSize: 20)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            entry.key,
                            style: const TextStyle(fontWeight: FontWeight.w500),
                          ),
                        ),
                        Text(
                          '${entry.value} day${entry.value > 1 ? 's' : ''}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: Colors.blueGrey,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    LinearProgressIndicator(
                      value: total > 0 ? entry.value / total : 0,
                      backgroundColor: Colors.grey[200],
                      valueColor: AlwaysStoppedAnimation(Color(moodData['color'])),
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    const SizedBox(height: 4),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        '${percentage.toStringAsFixed(1)}%',
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ),
                  ],
                ),
              );
            }),
            if (total == 0) ...[
              const SizedBox(height: 16),
              const Column(
                children: [
                  Icon(Icons.emoji_emotions_outlined, size: 48, color: Colors.grey),
                  SizedBox(height: 8),
                  Text(
                    'No mood data for this month',
                    style: TextStyle(color: Colors.grey),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildWeeklyTrend(Map<DateTime, String> weeklyData) {
    final weekDays = weeklyData.entries.toList();
    final hasData = weekDays.any((day) => day.value.isNotEmpty);
    
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.timeline_outlined, size: 20, color: Colors.blueGrey),
                SizedBox(width: 8),
                Text(
                  'Weekly Mood Trend',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 120,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: weekDays.asMap().entries.map((entry) {
                  final index = entry.key;
                  final dayEntry = entry.value;
                  final moodType = dayEntry.value;
                  final moodData = moodType.isNotEmpty 
                      ? MoodTypes.moods[moodType] 
                      : null;
                  
                  return Expanded(
                    child: Column(
                      children: [
                        Text(
                          _getDayName(dayEntry.key.weekday),
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Expanded(
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 2),
                            decoration: BoxDecoration(
                              color: moodData != null 
                                  ? Color(moodData['color']).withOpacity(0.7)
                                  : Colors.grey[300],
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(4),
                                topRight: Radius.circular(4),
                              ),
                            ),
                            child: moodData != null
                                ? Center(
                                    child: Text(
                                      moodData['emoji'],
                                      style: const TextStyle(fontSize: 18),
                                    ),
                                  )
                                : null,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            color: moodData != null ? Color(moodData['color']).withOpacity(0.2) : null,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              '${dayEntry.key.day}',
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w600,
                                color: moodData != null ? Color(moodData['color']) : Colors.grey,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
            if (!hasData) ...[
              const SizedBox(height: 16),
              const Text(
                'Log moods to see your weekly trend',
                style: TextStyle(color: Colors.grey, fontSize: 12),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildMoodInsights(Map<String, int> monthlyData) {
    if (monthlyData.isEmpty) {
      return const SizedBox();
    }

    final mostFrequentMood = monthlyData.entries.reduce((a, b) => a.value > b.value ? a : b);
    final totalEntries = monthlyData.values.fold(0, (sum, count) => sum + count);
    final averageMood = monthlyData.entries.fold(0.0, (sum, entry) {
      return sum + (MoodTypes.moods[entry.key]!['value'] * entry.value);
    }) / totalEntries;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.insights_outlined, size: 20, color: Colors.blueGrey),
                SizedBox(width: 8),
                Text(
                  'Monthly Insights',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildInsightRow(
              'Most Frequent Mood',
              '${MoodTypes.moods[mostFrequentMood.key]!['emoji']} ${mostFrequentMood.key}',
              '${mostFrequentMood.value} days',
            ),
            const SizedBox(height: 12),
            _buildInsightRow(
              'Total Entries',
              '$totalEntries mood${totalEntries > 1 ? 's' : ''} logged',
              'This month',
            ),
            const SizedBox(height: 12),
            _buildInsightRow(
              'Average Mood',
              _getMoodDescription(averageMood),
              'Based on $totalEntries entries',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInsightRow(String title, String value, String subtitle) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                ),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        Text(
          subtitle,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }

  String _getMoodDescription(double averageValue) {
    if (averageValue >= 4) return '😊 Very Positive';
    if (averageValue >= 3) return '🙂 Positive';
    if (averageValue >= 2) return '😐 Neutral';
    return '😔 Low';
  }

  Map<String, int> _getMonthlyData() {
    final now = DateTime.now();
    final monthMoods = moods.where((mood) =>
      mood.date.year == now.year && mood.date.month == now.month
    );
    
    final Map<String, int> distribution = {};
    
    for (final mood in monthMoods) {
      distribution[mood.moodType] = (distribution[mood.moodType] ?? 0) + 1;
    }
    
    return distribution;
  }

  Map<DateTime, String> _getWeeklyData() {
    final Map<DateTime, String> weeklyData = {};
    final now = DateTime.now();
    
    // Get last 7 days
    for (int i = 6; i >= 0; i--) {
      final date = DateTime(now.year, now.month, now.day - i);
      weeklyData[date] = '';
    }
    
    // Fill with mood data
    for (final mood in moods) {
      final moodDate = DateTime(mood.date.year, mood.date.month, mood.date.day);
      if (weeklyData.containsKey(moodDate)) {
        weeklyData[moodDate] = mood.moodType;
      }
    }
    
    return weeklyData;
  }

  String _getDayName(int weekday) {
    const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    return days[weekday - 1];
  }
}