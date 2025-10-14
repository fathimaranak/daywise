import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../screens/tasks_screen.dart';
import '../screens/habit_screen.dart';
import '../screens/mood_screen.dart';
import '../providers/task_provider.dart';
import '../providers/habit_provider.dart';
import '../providers/mood_provider.dart';
import '../models/mood_entry.dart';
import '../models/task.dart';
import '../models/habit.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer3<TaskProvider, HabitProvider, MoodProvider>(
        builder: (context, taskProvider, habitProvider, moodProvider, child) {
          // Get today's data from providers
          final todayTasks = _getTodayTasks(taskProvider.tasks);
          final todayHabits = _getTodayHabits(habitProvider.habits);
          final todayMood = _getTodayMood(moodProvider.moods);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Welcome Section 
                _buildWelcomeSection(),
                const SizedBox(height: 24),

                // Quick Stats
                _buildQuickStats(todayTasks, todayHabits, todayMood),
                const SizedBox(height: 24),

                // Today's Overview
                const Text(
                  "Today's Overview",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.blueGrey,
                  ),
                ),
                const SizedBox(height: 16),

                // Tasks Card 
                _buildTasksCard(context, todayTasks),
                const SizedBox(height: 16),

                // Habits Card 
                _buildHabitsCard(context, todayHabits),
                const SizedBox(height: 16),

                // Mood Card 
                _buildMoodCard(context, todayMood),
                const SizedBox(height: 16),

                // Quick Actions
                _buildQuickActions(context),
              ],
            ),
          );
        },
      ),
    );
  }

  /// Builds the welcome section with greeting message
  /// Returns a styled container with greeting text based on time of day
  Widget _buildWelcomeSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.blue.shade100,
            Colors.purple.shade100,
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _getGreeting(),
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.blueGrey,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            "Let's make today productive! 🌟",
            style: TextStyle(
              fontSize: 14,
              color: Colors.blueGrey,
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the quick stats section showing tasks, habits, and mood progress
  /// [tasks] - List of today's tasks
  /// [habits] - List of today's habits  
  /// [mood] - Today's mood entry (nullable)
  /// Returns a row of stat cards
  Widget _buildQuickStats(List<Task> tasks, List<Habit> habits, MoodEntry? mood) {
    // Calculate completed counts
    final completedTasks = tasks.where((task) => task.isCompleted).length;
    final completedHabits = habits.where((habit) => habit.isCompletedToday()).length;

    return Row(
      children: [
        // Tasks Stat
        Expanded(
          child: _buildStatCard(
            icon: Icons.task_alt,
            value: '$completedTasks/${tasks.length}',
            label: 'Tasks Done',
            color: Colors.green,
          ),
        ),
        const SizedBox(width: 12),

        // Habits Stat
        Expanded(
          child: _buildStatCard(
            icon: Icons.auto_awesome,
            value: '$completedHabits/${habits.length}',
            label: 'Habits Done',
            color: Colors.orange,
          ),
        ),
        const SizedBox(width: 12),

        // Mood Stat
        Expanded(
          child: _buildStatCard(
            icon: Icons.emoji_emotions,
            value: mood != null ? _getMoodEmoji(mood.moodType) : '😊',
            label: mood?.moodType ?? 'No mood',
            color: Colors.blue,
          ),
        ),
      ],
    );
  }

  /// Builds an individual stat card with icon, value, and label
  /// [icon] - Icon to display
  /// [value] - Main value/text to show
  /// [label] - Description label
  /// [color] - Primary color for the card
  /// Returns a styled stat card widget
  Widget _buildStatCard({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            color.withOpacity(0.2),
            color.withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: color.withOpacity(0.8),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  /// Builds the tasks card showing today's tasks with progress
  /// [context] - BuildContext for navigation
  /// [tasks] - List of today's tasks
  /// Returns a styled tasks card widget
  Widget _buildTasksCard(BuildContext context, List<Task> tasks) {
    // Calculate progress percentage
    final completedCount = tasks.where((task) => task.isCompleted).length;
    final progress = tasks.isEmpty ? 0.0 : completedCount / tasks.length;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.green.shade50,
            Colors.lightGreen.shade50,
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.green.shade100),
        boxShadow: [
          BoxShadow(
            color: Colors.green.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with icon and count
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.task, color: Colors.green.shade700),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Today\'s Tasks',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '$completedCount/${tasks.length}',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.green.shade700,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            
            // Progress bar
            LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.green.shade100,
              color: Colors.green,
              minHeight: 6,
              borderRadius: BorderRadius.circular(3),
            ),
            const SizedBox(height: 8),
            
            // Tasks list or empty state
            if (tasks.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  'No tasks for today',
                  style: TextStyle(color: Colors.green),
                ),
              )
            else
              // Show up to 3 tasks
              ...tasks.take(3).map((task) => _buildTaskItem(task)),
            
            // View all button if there are more than 3 tasks
            if (tasks.length > 3)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: TextButton(
                  onPressed: () => _navigateToTasks(context),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.green, 
                  ),
                  child: const Text('View All Tasks'),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Builds an individual task item with completion status
  /// [task] - The task to display
  /// Returns a task list item widget
  /// Builds an individual task item with completion status
/// [task] - The task to display
/// Returns a task list item widget
Widget _buildTaskItem(Task task) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      children: [
        // Completion indicator
        Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            color: task.isCompleted ? Colors.green : Colors.white,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.green),
          ),
          child: task.isCompleted
              ? const Icon(Icons.check, size: 12, color: Colors.white)
              : null,
        ),
        const SizedBox(width: 12),
        // Task title - REMOVED THE STRIKETHROUGH
        Expanded(
          child: Text(
            task.title,
            style: TextStyle(
              fontSize: 14,
              color: task.isCompleted ? Colors.green : Colors.green.shade800,
              fontWeight: task.isCompleted ? FontWeight.normal : FontWeight.w500,
            ),
          ),
        ),
      ],
    ),
  );
}
  /// Builds the habits card showing today's habits with progress
  /// [context] - BuildContext for navigation
  /// [habits] - List of today's habits
  /// Returns a styled habits card widget
  Widget _buildHabitsCard(BuildContext context, List<Habit> habits) {
    // Calculate progress percentage
    final completedCount = habits.where((habit) => habit.isCompletedToday()).length;
    final progress = habits.isEmpty ? 0.0 : completedCount / habits.length;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.orange.shade50,
            Colors.amber.shade50,
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.orange.shade100),
        boxShadow: [
          BoxShadow(
            color: Colors.orange.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with icon and count
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.auto_awesome, color: Colors.orange.shade700),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Today\'s Habits',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.orange,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '$completedCount/${habits.length}',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.orange.shade700,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            
            // Progress bar
            LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.orange.shade100,
              color: Colors.orange,
              minHeight: 6,
              borderRadius: BorderRadius.circular(3),
            ),
            const SizedBox(height: 8),
            
            // Habits list or empty state
            if (habits.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  'No habits for today',
                  style: TextStyle(color: Colors.orange),
                ),
              )
            else
              // Show up to 3 habits
              ...habits.take(3).map((habit) => _buildHabitItem(habit)),
            
            // View all button if there are more than 3 habits
            if (habits.length > 3)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: TextButton(
                  onPressed: () => _navigateToHabits(context),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.orange,
                  ),
                  child: const Text('View All Habits'),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Builds an individual habit item with completion status and streak
  /// [habit] - The habit to display
  /// Returns a habit list item widget
  Widget _buildHabitItem(Habit habit) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          // Completion indicator
          Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: habit.isCompletedToday() ? Colors.orange : Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.orange),
            ),
            child: habit.isCompletedToday()
                ? const Icon(Icons.check, size: 12, color: Colors.white)
                : null,
          ),
          const SizedBox(width: 12),
          // Habit name
          Expanded(
            child: Text(
              habit.name,
              style: TextStyle(
                fontSize: 14,
                color: habit.isCompletedToday() ? Colors.orange : Colors.orange.shade800,
                fontWeight: habit.isCompletedToday() ? FontWeight.bold : FontWeight.w500,
              ),
            ),
          ),
          // Streak indicator
          if (habit.currentStreak > 0)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '🔥 ${habit.currentStreak}',
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.orange.shade700,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// Builds the mood card showing today's mood entry
  /// [context] - BuildContext for navigation
  /// [mood] - Today's mood entry (nullable)
  /// Returns a styled mood card widget
  Widget _buildMoodCard(BuildContext context, MoodEntry? mood) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.blue.shade50,
            Colors.lightBlue.shade50,
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.blue.shade100),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with icon and mood display
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.emoji_emotions, color: Colors.blue.shade700),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Today\'s Mood',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
                const Spacer(),
                // Mood badge if mood exists
                if (mood != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Color(MoodTypes.moods[mood.moodType]!['color']).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _getMoodEmoji(mood.moodType),
                          style: const TextStyle(fontSize: 16),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          mood.moodType,
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(MoodTypes.moods[mood.moodType]!['color']),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            
            // Mood content - either logged mood or prompt to log
            if (mood == null)
              Column(
                children: [
                  const Icon(Icons.sentiment_neutral, size: 48, color: Colors.blue),
                  const SizedBox(height: 8),
                  const Text(
                    'No mood logged today',
                    style: TextStyle(
                      color: Colors.blue,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: () => _navigateToMood(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Log Your Mood'),
                  ),
                ],
              )
            else
              Column(
                children: [
                  // Mood emoji
                  Text(
                    _getMoodEmoji(mood.moodType),
                    style: const TextStyle(fontSize: 48),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'You\'re feeling ${mood.moodType} today',
                    style: const TextStyle(
                      color: Colors.blue,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: () => _navigateToMood(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('View Mood Tracker'),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  /// Builds the quick actions section with buttons for common actions
  /// [context] - BuildContext for navigation
  /// Returns a quick actions widget
  Widget _buildQuickActions(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Quick Actions',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.blueGrey,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                // Add Task button
                Expanded(
                  child: _buildActionButton(
                    context: context,
                    icon: Icons.add_task,
                    label: 'Add Task',
                    onTap: () => _navigateToTasks(context),
                    color: Colors.green,
                  ),
                ),
                const SizedBox(width: 12),
                // Add Habit button
                Expanded(
                  child: _buildActionButton(
                    context: context,
                    icon: Icons.auto_awesome,
                    label: 'Add Habit',
                    onTap: () => _navigateToHabits(context),
                    color: Colors.orange,
                  ),
                ),
                const SizedBox(width: 12),
                // Log Mood button
                Expanded(
                  child: _buildActionButton(
                    context: context,
                    icon: Icons.emoji_emotions,
                    label: 'Log Mood',
                    onTap: () => _navigateToMood(context),
                    color: Colors.blue,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Builds an individual action button
  /// [context] - BuildContext for navigation
  /// [icon] - Button icon
  /// [label] - Button text label
  /// [onTap] - Tap callback function
  /// [color] - Button color theme
  /// Returns an action button widget
  Widget _buildActionButton({
    required BuildContext context,
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    required Color color,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: color,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // ============ HELPER METHODS ============

  /// Returns a greeting message based on current time of day
  /// Returns String with appropriate greeting and emoji
  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning! ☀️';
    if (hour < 17) return 'Good Afternoon! 🌤️';
    return 'Good Evening! 🌙';
  }

  /// Returns the emoji for a given mood type
  /// [moodType] - The mood type string
  /// Returns String emoji for the mood
  String _getMoodEmoji(String moodType) {
    return MoodTypes.moods[moodType]?['emoji'] ?? '😊';
  }

  /// Filters and returns today's tasks
  /// [allTasks] - Complete list of all tasks
  /// Returns List<Task> containing today's tasks
  List<Task> _getTodayTasks(List<Task> allTasks) {
    // Note: This currently returns all tasks. Could be enhanced to filter by date
    return allTasks;
  }

  /// Filters and returns today's habits
  /// [allHabits] - Complete list of all habits
  /// Returns List<Habit> containing today's habits
  List<Habit> _getTodayHabits(List<Habit> allHabits) {
    // Note: This currently returns all habits. Could be enhanced to filter by schedule
    return allHabits;
  }

  /// Finds and returns today's mood entry
  /// [allMoods] - Complete list of all mood entries
  /// Returns MoodEntry? - today's mood or null if not logged
  MoodEntry? _getTodayMood(List<MoodEntry> allMoods) {
    final today = DateTime.now();
    final todayMoods = allMoods.where((mood) {
      // Compare dates (ignoring time)
      final moodDate = DateTime(mood.date.year, mood.date.month, mood.date.day);
      final todayDate = DateTime(today.year, today.month, today.day);
      return moodDate.isAtSameMomentAs(todayDate);
    }).toList();
    
    // Return the most recent mood entry for today
    return todayMoods.isNotEmpty ? todayMoods.last : null;
  }

  // ============ NAVIGATION METHODS ============

  /// Navigates to the Tasks screen
  /// [context] - BuildContext for navigation
  void _navigateToTasks(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const TasksScreen()),
    );
  }

  /// Navigates to the Habits screen
  /// [context] - BuildContext for navigation
  void _navigateToHabits(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const HabitScreen()),
    );
  }

  /// Navigates to the Mood screen
  /// [context] - BuildContext for navigation
  void _navigateToMood(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const MoodScreen()),
    );
  }
}