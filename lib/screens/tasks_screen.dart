import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/task_provider.dart';
import '../models/task.dart';

class TasksScreen extends StatelessWidget {
  const TasksScreen({super.key});

  // 🎨 Same pastel colors as habit tracker
  /// List of pastel colors used for task cards in a rotating pattern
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
    // Access the task provider to manage task state
    final taskProvider = Provider.of<TaskProvider>(context);
    // Controller for the task input field
    final TextEditingController controller = TextEditingController();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text(
          'Tasks',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF8BC6EC), // Light blue color
        foregroundColor: Colors.white,
        elevation: 3,
        actions: [
          // Add task button in app bar
          IconButton(
            icon: const Icon(Icons.add, color: Colors.white),
            onPressed: () => _showAddTaskDialog(context, controller),
          ),
        ],
      ),
      // Show empty state if no tasks, otherwise show task list
      body: taskProvider.tasks.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    "📝",
                    style: TextStyle(fontSize: 90),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    "No tasks yet!\nStart adding some ✨",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 24,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: taskProvider.tasks.length,
              itemBuilder: (context, index) {
                final Task task = taskProvider.tasks[index];
                // Assign a color from pastelColors list in rotating fashion
                final taskColor = pastelColors[index % pastelColors.length];

                return Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: ListTile(
                    // Circular colored container with completion indicator
                    leading: Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: taskColor.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(25),
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // Tappable completion indicator
                          GestureDetector(
                            onTap: () => taskProvider.toggleDone(task),
                            child: Icon(
                              task.isCompleted
                                  ? Icons.check_circle
                                  : Icons.radio_button_unchecked,
                              color: taskColor,
                              size: 28,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Task title with strikethrough if completed
                    title: Text(
                      task.title,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                        decoration: task.isCompleted
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                      ),
                    ),
                    // Show scheduled time and status if task has a reminder
                    subtitle: task.scheduledTime != null
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 4),
                              // Reminder time display
                              Row(
                                children: [
                                  Icon(Icons.access_time, size: 14, color: Colors.grey[600]),
                                  const SizedBox(width: 4),
                                  Text(
                                    "Remind at: ${TimeOfDay.fromDateTime(task.scheduledTime!).format(context)}",
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey[600],
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                              // Show incomplete status for pending tasks
                              if (!task.isCompleted) ...[
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Icon(Icons.warning, size: 14, color: Colors.orange),
                                    const SizedBox(width: 4),
                                    Text(
                                      'Pending',
                                      style: TextStyle(fontSize: 12, color: Colors.orange),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          )
                        : null,
                    // Context menu for task actions (delete)
                    trailing: PopupMenuButton(
                      itemBuilder: (context) => [
                        const PopupMenuItem(value: 'delete', child: Text('Delete')),
                      ],
                      onSelected: (value) {
                        if (value == 'delete') {
                          _showDeleteDialog(context, task, taskProvider);
                        }
                      },
                    ),
                  ),
                );
              },
            ),
    );
  }

  /// Shows a dialog to add a new task with optional reminder time
  /// [context] - BuildContext for showing dialog and accessing providers
  /// [controller] - TextEditingController for the task title input field
  void _showAddTaskDialog(BuildContext context, TextEditingController controller) {
    // Variable to store the selected reminder time
    DateTime? pickedTime;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text(
          'Add New Task',
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Task title input field
            TextFormField(
              controller: controller,
              decoration: const InputDecoration(
                labelText: 'Task Title',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            // Time picker button for setting reminders
            ElevatedButton.icon(
              icon: const Icon(Icons.access_time, color: Colors.white),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF8BC6EC),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () async {
                // Show time picker and store selected time
                TimeOfDay? time = await showTimePicker(
                  context: context,
                  initialTime: TimeOfDay.now(),
                );
                if (time != null) {
                  final now = DateTime.now();
                  pickedTime = DateTime(
                    now.year,
                    now.month,
                    now.day,
                    time.hour,
                    time.minute,
                  );
                }
              },
              label: const Text("Pick Reminder Time"),
            ),
            const SizedBox(height: 8),
            // Informational text about reminders
            const Text(
              'You will receive reminders for your tasks',
              style: TextStyle(fontSize: 12, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          // Cancel button
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          // Add task button - only enabled when title is not empty
          ElevatedButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                final taskProvider = Provider.of<TaskProvider>(context, listen: false);
                taskProvider.addTask(controller.text, pickedTime);
                controller.clear();
                Navigator.pop(context);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF8BC6EC),
            ),
            child: const Text('Add Task', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  /// Shows a confirmation dialog before deleting a task
  /// [context] - BuildContext for showing dialog
  /// [task] - The task to be deleted
  /// [taskProvider] - The task provider to perform the deletion
  void _showDeleteDialog(BuildContext context, Task task, TaskProvider taskProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Task'),
        content: Text('Are you sure you want to delete "${task.title}"?'),
        actions: [
          // Cancel deletion
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          // Confirm deletion
          TextButton(
            onPressed: () {
              taskProvider.deleteTask(task);
              Navigator.pop(context);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    ); 
  }
}