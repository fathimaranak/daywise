import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../providers/habit_provider.dart';
import '../models/habit.dart';

class HabitScreen extends StatelessWidget {
  const HabitScreen({super.key});

  // 🎨 Pastel color palette for habit cards (rotating assignment)
  static const List<Color> pastelColors = [
    Color(0xFFFFB7B7), // Light red
    Color(0xFFFFD8B7), // Light orange
    Color(0xFFFFFFB7), // Light yellow
    Color(0xFFB7FFC3), // Light green
    Color(0xFFB7E3FF), // Light blue
    Color(0xFFD7B7FF), // Light purple
    Color(0xFFFFB7EC), // Light pink
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: Consumer<HabitProvider>(
        builder: (context, habitProvider, child) {
          // Show loading indicator while habits are being fetched
          if (habitProvider.isLoading) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Loading your habits...'),
                ],
              ),
            );
          }

          // Get today's habits and all habits
          final todayHabits = habitProvider.getTodayHabits();
          final allHabits = habitProvider.habits;

          // Check for incomplete habits after frame is built (for notifications)
          WidgetsBinding.instance.addPostFrameCallback((_) {
            habitProvider.checkAndNotifyIncompleteHabits();
          });

          return CustomScrollView(
            slivers: [
              // App bar with add button
              SliverAppBar(
                title: const Text(
                  'Habits',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                backgroundColor: const Color(0xFF8BC6EC),
                floating: true, // App bar appears when scrolling up
                actions: [
                  IconButton(
                    icon: const Icon(Icons.add, color: Colors.white),
                    onPressed: () => _showAddHabitDialog(context),
                  ),
                ],
              ),
              
              // Today's Habits Section Header
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Section title
                      Text(
                        "Today's Habits",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[700],
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Progress counter
                      Text(
                        "${todayHabits.where((h) => h.isCompletedToday()).length} of ${todayHabits.length} completed",
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              // Today's Habits List
              if (todayHabits.isNotEmpty)
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final habit = todayHabits[index];
                      return _buildHabitCard(context, habit, true);
                    },
                    childCount: todayHabits.length,
                  ),
                )
              else
                // Empty state for today's habits
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Text(
                      "No habits scheduled for today. Add some habits!",
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                ),
              
              // All Habits Section Header
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    "All Habits",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[700],
                    ),
                  ),
                ),
              ),
              
              // All Habits List
              if (allHabits.isNotEmpty)
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final habit = allHabits[index];
                      return _buildHabitCard(context, habit, false);
                    },
                    childCount: allHabits.length,
                  ),
                )
              else
                // Empty state for all habits
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Text(
                      "No habits yet. Add your first habit!",
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  /// Builds an individual habit card for display in the list
  /// [context] - BuildContext for accessing providers and navigation
  /// [habit] - The habit object to display
  /// [isToday] - Whether this habit is scheduled for today
  /// Returns a styled habit card widget
  Widget _buildHabitCard(BuildContext context, Habit habit, bool isToday) {
    final completed = habit.isCompletedToday();
    final color = habit.color;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        // Circular colored container with completion indicator
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: color.withOpacity(0.3),
            borderRadius: BorderRadius.circular(25),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Show checkbox for today's habits, repeat icon for others
              if (isToday)
                Checkbox(
                  value: completed,
                  onChanged: (value) {
                    Provider.of<HabitProvider>(context, listen: false)
                        .toggleHabitCompletion(habit.id, value ?? false);
                  },
                  shape: const CircleBorder(),
                  fillColor: WidgetStateProperty.all(color),
                ),
              if (!isToday)
                Icon(
                  Icons.repeat,
                  color: color,
                ),
            ],
          ),
        ),
        // Habit name with strikethrough if completed
        title: Text(
          habit.name,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            decoration: completed ? TextDecoration.lineThrough : null,
            color: completed ? Colors.grey : Colors.black87,
          ),
        ),
        // Habit details and metadata
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Habit description
            Text(habit.description),
            const SizedBox(height: 4),
            // Streak information
            Row(
              children: [
                Icon(Icons.local_fire_department, size: 16, color: Colors.orange),
                const SizedBox(width: 4),
                Text('${habit.currentStreak} day streak'),
              ],
            ),
            // Warning for incomplete today habits
            if (isToday && !completed) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(Icons.warning, size: 14, color: Colors.orange),
                  const SizedBox(width: 4),
                  Text(
                    'Not completed today',
                    style: TextStyle(fontSize: 12, color: Colors.orange),
                  ),
                ],
              ),
            ],
          ],
        ),
        // Context menu for edit/delete actions
        trailing: PopupMenuButton(
          itemBuilder: (context) => [
            const PopupMenuItem(value: 'edit', child: Text('Edit')),
            const PopupMenuItem(value: 'delete', child: Text('Delete')),
          ],
          onSelected: (value) {
            if (value == 'edit') {
              _showEditHabitDialog(context, habit);
            } else if (value == 'delete') {
              _showDeleteDialog(context, habit);
            }
          },
        ),
      ),
    );
  }

  /// Shows the add habit dialog
  /// [context] - BuildContext for showing dialog
  void _showAddHabitDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => HabitDialog(
        onSave: (habit) {
          Provider.of<HabitProvider>(context, listen: false).addHabit(habit);
        },
      ),
    );
  }

  /// Shows the edit habit dialog with pre-filled data
  /// [context] - BuildContext for showing dialog
  /// [habit] - The habit to edit
  void _showEditHabitDialog(BuildContext context, Habit habit) {
    showDialog(
      context: context,
      builder: (context) => HabitDialog(
        habit: habit,
        onSave: (updatedHabit) {
          Provider.of<HabitProvider>(context, listen: false).updateHabit(updatedHabit);
        },
      ),
    );
  }

  /// Shows confirmation dialog before deleting a habit
  /// [context] - BuildContext for showing dialog
  /// [habit] - The habit to delete
  void _showDeleteDialog(BuildContext context, Habit habit) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Habit'),
        content: Text('Are you sure you want to delete "${habit.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Provider.of<HabitProvider>(context, listen: false).deleteHabit(habit.id);
              Navigator.pop(context);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

/// Dialog for adding or editing habits
class HabitDialog extends StatefulWidget {
  final Habit? habit;
  final Function(Habit) onSave;

  const HabitDialog({super.key, this.habit, required this.onSave});

  @override
  State<HabitDialog> createState() => _HabitDialogState();
}

class _HabitDialogState extends State<HabitDialog> {
  final _formKey = GlobalKey<FormState>();
  late String _name;
  late String _description;
  late List<int> _frequency;
  late Color _selectedColor;

  @override
  void initState() {
    super.initState();
    // Initialize form fields with existing habit data or defaults
    _name = widget.habit?.name ?? '';
    _description = widget.habit?.description ?? '';
    _frequency = widget.habit?.frequency ?? [];
    _selectedColor = widget.habit?.color ?? HabitScreen.pastelColors.first;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.habit == null ? 'Add Habit' : 'Edit Habit'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Habit name input field
              TextFormField(
                initialValue: _name,
                decoration: const InputDecoration(labelText: 'Habit Name'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a habit name';
                  }
                  return null;
                },
                onChanged: (value) => _name = value,
              ),
              // Habit description input field (optional)
              TextFormField(
                initialValue: _description,
                decoration: const InputDecoration(labelText: 'Description (optional)'),
                onChanged: (value) => _description = value,
              ),
              const SizedBox(height: 16),
              
              // Frequency selection section
              const Text('Frequency:'),
              Wrap(
                children: List.generate(7, (index) {
                  final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
                  return FilterChip(
                    label: Text(days[index]),
                    selected: _frequency.contains(index),
                    onSelected: (selected) {
                      setState(() {
                        if (selected) {
                          _frequency.add(index);
                        } else {
                          _frequency.remove(index);
                        }
                      });
                    },
                  );
                }),
              ),
              // Warning if no days selected
              if (_frequency.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 8.0),
                  child: Text(
                    'Please select at least one day',
                    style: TextStyle(color: Colors.red, fontSize: 12),
                  ),
                ),
              const SizedBox(height: 16),
              
              // Color selection section
              const Text('Color:'),
              Wrap(
                spacing: 8,
                children: HabitScreen.pastelColors.map((color) {
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedColor = color;
                      });
                    },
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        // Highlight selected color with border
                        border: _selectedColor.value == color.value
                            ? Border.all(color: Colors.black, width: 2)
                            : null,
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              
              // Informational text about reminders
              const Text(
                'You will receive reminders for incomplete habits in the evening',
                style: TextStyle(fontSize: 12, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
      actions: [
        // Cancel button
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        // Save button
        ElevatedButton(
          onPressed: _saveHabit,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF8BC6EC),
          ),
          child: const Text('Save', style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }

  /// Validates and saves the habit data
  void _saveHabit() {
    if (_formKey.currentState!.validate()) {
      // Validate that at least one day is selected
      if (_frequency.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select at least one day')),
        );
        return;
      }
      
      // Create new or updated habit object
      final habit = Habit(
        id: widget.habit?.id ?? const Uuid().v4(), // Generate new ID for new habits
        name: _name,
        description: _description,
        frequency: _frequency,
        color: _selectedColor,
      );
      
      // Call the save callback
      widget.onSave(habit);
      Navigator.pop(context);
    }
  }
}