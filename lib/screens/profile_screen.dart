import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/task_provider.dart';
import '../providers/habit_provider.dart';
import '../providers/mood_provider.dart';
import '../models/habit.dart';
import '../models/mood_entry.dart'; // ADD THIS IMPORT

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Consumer3<TaskProvider, HabitProvider, MoodProvider>(
        builder: (context, taskProvider, habitProvider, moodProvider, child) {
          // Calculate stats from all providers
          final totalTasks = taskProvider.tasks.length;
          final completedTasks = taskProvider.tasks.where((task) => task.isCompleted).length;
          final totalHabits = habitProvider.habits.length;
          final totalMoods = moodProvider.moods.length;
          
          // Calculate streaks from habits
          final currentStreak = _calculateCurrentStreak(habitProvider.habits);
          final longestStreak = _calculateLongestStreak(habitProvider.habits);
          
          // Calculate mood distribution from mood entries
          final moodDistribution = _calculateMoodDistribution(moodProvider.moods);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // User Info Section
                _buildUserInfoSection(context),
                const SizedBox(height: 24),

                // Progress Stats Section
                _buildProgressStatsSection(
                  totalTasks: totalTasks,
                  completedTasks: completedTasks,
                  totalHabits: totalHabits,
                  totalMoods: totalMoods,
                  currentStreak: currentStreak,
                  longestStreak: longestStreak,
                ),
                const SizedBox(height: 24),

                // Mood Insights Section
                _buildMoodInsightsSection(moodDistribution),
                const SizedBox(height: 24),

                // Achievements Section
                _buildAchievementsSection(
                  completedTasks: completedTasks,
                  currentStreak: currentStreak,
                  totalMoods: totalMoods,
                ),
                const SizedBox(height: 24),

                // Settings Section
                _buildSettingsSection(context),
              ],
            ),
          );
        },
      ),
    );
  }

  /// Builds the user information section with avatar and tagline
  /// [context] - BuildContext for accessing theme and styling
  /// Returns a styled container with user info
  Widget _buildUserInfoSection(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).primaryColor.withOpacity(0.1),
            Colors.purple.withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Theme.of(context).primaryColor.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          // User avatar
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.person,
              size: 40,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          
          // User name
          const Text(
            'DayWise User',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.blueGrey,
            ),
          ),
          const SizedBox(height: 4),
          
          // Dynamic tagline based on user progress
          Text(
            _getUserTagline(completedTasks: 0, currentStreak: 0), // We'll pass actual values later
            style: const TextStyle(
              color: Colors.grey,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the progress statistics section with task, habit, mood, and streak data
  /// [totalTasks] - Total number of tasks created
  /// [completedTasks] - Number of completed tasks
  /// [totalHabits] - Total number of habits being tracked
  /// [totalMoods] - Total number of mood entries logged
  /// [currentStreak] - Current longest habit streak
  /// [longestStreak] - All-time longest habit streak
  /// Returns a column with progress statistics cards
  Widget _buildProgressStatsSection({
    required int totalTasks,
    required int completedTasks,
    required int totalHabits,
    required int totalMoods,
    required int currentStreak,
    required int longestStreak,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section title
        const Text(
          'Progress Overview',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.blueGrey,
          ),
        ),
        const SizedBox(height: 16),
        
        // First row of stats: Tasks and Habits
        Row(
          children: [
            // Tasks completed card
            Expanded(
              child: _buildStatCard(
                icon: Icons.task_alt,
                value: completedTasks.toString(),
                label: 'Tasks Completed',
                color: Colors.green,
                subtitle: 'out of $totalTasks',
              ),
            ),
            const SizedBox(width: 12),
            // Habits tracked card
            Expanded(
              child: _buildStatCard(
                icon: Icons.auto_awesome,
                value: totalHabits.toString(),
                label: 'Habits Tracked',
                color: Colors.orange,
                subtitle: 'active',
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        
        // Second row of stats: Moods and Streaks
        Row(
          children: [
            // Moods logged card
            Expanded(
              child: _buildStatCard(
                icon: Icons.emoji_emotions,
                value: totalMoods.toString(),
                label: 'Moods Logged',
                color: Colors.blue,
                subtitle: 'total',
              ),
            ),
            const SizedBox(width: 12),
            // Streak card
            Expanded(
              child: _buildStatCard(
                icon: Icons.local_fire_department,
                value: '$currentStreak days',
                label: 'Current Streak',
                color: Colors.red,
                subtitle: 'longest: $longestStreak',
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Builds the mood insights section showing mood distribution
  /// [moodDistribution] - Map of mood types to their frequency counts
  /// Returns a column with mood insights data
  Widget _buildMoodInsightsSection(Map<String, int> moodDistribution) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section title
        const Text(
          'Mood Insights',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.blueGrey,
          ),
        ),
        const SizedBox(height: 16),
        
        // Mood distribution container
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.blue.shade50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.blue.shade100),
          ),
          child: Column(
            children: [
              // Show empty state if no mood data
              if (moodDistribution.isEmpty)
                const Text(
                  'No mood data yet',
                  style: TextStyle(color: Colors.blue),
                )
              else
                // Display each mood type with count
                Column(
                  children: moodDistribution.entries.map((entry) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          // Mood emoji
                          Text(
                            _getMoodEmoji(entry.key),
                            style: const TextStyle(fontSize: 16),
                          ),
                          const SizedBox(width: 12),
                          // Mood type and count
                          Expanded(
                            child: Text(
                              '${entry.key}: ${entry.value} times',
                              style: const TextStyle(color: Colors.blue),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
            ],
          ),
        ),
      ],
    );
  }

  /// Builds the achievements section with unlockable badges
  /// [completedTasks] - Number of completed tasks for achievement criteria
  /// [currentStreak] - Current streak for achievement criteria
  /// [totalMoods] - Total moods logged for achievement criteria
  /// Returns a column with achievement badges
  Widget _buildAchievementsSection({
    required int completedTasks,
    required int currentStreak,
    required int totalMoods,
  }) {
    // Define all available achievements
    final achievements = [
      _buildAchievementBadge(
        title: 'First Steps',
        description: 'Complete your first task',
        icon: Icons.flag,
        unlocked: completedTasks > 0,
        color: Colors.green,
      ),
      _buildAchievementBadge(
        title: 'Streak Starter',
        description: '3-day habit streak',
        icon: Icons.local_fire_department,
        unlocked: currentStreak >= 3,
        color: Colors.orange,
      ),
      _buildAchievementBadge(
        title: 'Mood Tracker',
        description: 'Log 5 moods',
        icon: Icons.emoji_emotions,
        unlocked: totalMoods >= 5,
        color: Colors.blue,
      ),
      _buildAchievementBadge(
        title: 'Task Master',
        description: 'Complete 10 tasks',
        icon: Icons.star,
        unlocked: completedTasks >= 10,
        color: Colors.purple,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section title
        const Text(
          'Achievements',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.blueGrey,
          ),
        ),
        const SizedBox(height: 16),
        
        // Achievement badges in a wrap layout
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: achievements,
        ),
      ],
    );
  }

  /// Builds the settings section with various app options
  /// [context] - BuildContext for navigation and theming
  /// Returns a column with settings options
  Widget _buildSettingsSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section title
        const Text(
          'Settings',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.blueGrey,
          ),
        ),
        const SizedBox(height: 16),
        
        // Settings options container
        Container(
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Column(
            children: [
              // Theme setting
              _buildSettingsOption(
                icon: Icons.palette,
                title: 'Theme',
                subtitle: 'Light mode',
                onTap: () {},
                color: Colors.purple,
              ),
              // Notifications setting
              _buildSettingsOption(
                icon: Icons.notifications,
                title: 'Notifications',
                subtitle: 'Enabled',
                onTap: () {},
                color: Colors.orange,
              ),
              // Help & Support setting
              _buildSettingsOption(
                icon: Icons.help,
                title: 'Help & Support',
                subtitle: 'Get help',
                onTap: () {},
                color: Colors.blue,
              ),
              // About setting
              _buildSettingsOption(
                icon: Icons.info,
                title: 'About',
                subtitle: 'App version 1.0',
                onTap: () {},
                color: Colors.green,
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ============ REUSABLE WIDGETS ============

  /// Builds a statistics card with icon, value, and labels
  /// [icon] - Icon to display
  /// [value] - Main numeric value to show
  /// [label] - Primary description label
  /// [color] - Theme color for the card
  /// [subtitle] - Secondary information text
  /// Returns a styled stat card widget
  Widget _buildStatCard({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          // Icon
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          // Main value
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          // Primary label
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: color.withOpacity(0.8),
            ),
            textAlign: TextAlign.center,
          ),
          // Secondary subtitle
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 10,
              color: color.withOpacity(0.6),
            ),
          ),
        ],
      ),
    );
  }

  /// Builds an achievement badge that can be locked or unlocked
  /// [title] - Achievement title
  /// [description] - Achievement description
  /// [icon] - Icon for the achievement
  /// [unlocked] - Whether the achievement is unlocked
  /// [color] - Color theme for the achievement
  /// Returns an achievement badge widget
  Widget _buildAchievementBadge({
    required String title,
    required String description,
    required IconData icon,
    required bool unlocked,
    required Color color,
  }) {
    return Container(
      width: 120,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: unlocked ? color.withOpacity(0.1) : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: unlocked ? color.withOpacity(0.3) : Colors.grey.shade300,
        ),
      ),
      child: Column(
        children: [
          // Achievement icon
          Icon(
            icon,
            color: unlocked ? color : Colors.grey,
            size: 24,
          ),
          const SizedBox(height: 8),
          // Achievement title
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: unlocked ? color : Colors.grey,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          // Achievement description
          Text(
            description,
            style: TextStyle(
              fontSize: 10,
              color: unlocked ? color.withOpacity(0.8) : Colors.grey,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          // Lock/unlock indicator
          Icon(
            unlocked ? Icons.check_circle : Icons.lock,
            size: 16,
            color: unlocked ? color : Colors.grey,
          ),
        ],
      ),
    );
  }

  /// Builds a settings option list tile
  /// [icon] - Settings option icon
  /// [title] - Settings option title
  /// [subtitle] - Settings option subtitle/description
  /// [onTap] - Tap callback function
  /// [color] - Color theme for the option
  /// Returns a settings list tile widget
  Widget _buildSettingsOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    required Color color,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: color),
      ),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
    );
  }

  // ============ HELPER METHODS ============

  /// Generates a dynamic user tagline based on progress and streaks
  /// [completedTasks] - Number of completed tasks
  /// [currentStreak] - Current habit streak
  /// Returns an appropriate motivational tagline
  String _getUserTagline({required int completedTasks, required int currentStreak}) {
    if (completedTasks >= 10 && currentStreak >= 7) return 'Productivity Pro 🚀';
    if (completedTasks >= 5 || currentStreak >= 3) return 'Consistency Champion 🔥';
    if (completedTasks >= 1) return 'Getting Started 🌱';
    return 'Welcome to DayWise! 👋';
  }

  /// Returns the emoji representation for a mood type
  /// [moodType] - The mood type string
  /// Returns corresponding emoji or default happy emoji
  String _getMoodEmoji(String moodType) {
    // Use your existing MoodTypes or define a simple mapping
    final moodEmojis = {
      'happy': '😊',
      'calm': '😌', 
      'energetic': '💪',
      'tired': '😴',
      'stressed': '😫',
      'sad': '😢',
      'angry': '😠',
    };
    return moodEmojis[moodType] ?? '😊';
  }

  /// Calculates the current longest streak from all habits
  /// [habits] - List of all habits
  /// Returns the maximum current streak value
  int _calculateCurrentStreak(List<Habit> habits) {
    if (habits.isEmpty) return 0;
    int maxStreak = 0;
    for (final habit in habits) {
      if (habit.currentStreak > maxStreak) {
        maxStreak = habit.currentStreak;
      }
    }
    return maxStreak;
  }

  /// Calculates the all-time longest streak from all habits
  /// [habits] - List of all habits
  /// Returns the maximum longest streak value
  int _calculateLongestStreak(List<Habit> habits) {
    if (habits.isEmpty) return 0;
    int longest = 0;
    for (final habit in habits) {
      if (habit.longestStreak > longest) {
        longest = habit.longestStreak;
      }
    }
    return longest;
  }

  /// Calculates the distribution of mood types from mood entries
  /// [moods] - List of all mood entries
  /// Returns a map of mood types to their frequency counts
  Map<String, int> _calculateMoodDistribution(List<MoodEntry> moods) {
    final distribution = <String, int>{};
    for (final mood in moods) {
      distribution[mood.moodType] = (distribution[mood.moodType] ?? 0) + 1;
    }
    return distribution;
  }
}