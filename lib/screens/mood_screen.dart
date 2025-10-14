import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/mood_provider.dart';
import '../widgets/mood_widgets/mood_selector.dart';
import '../widgets/mood_widgets/mood_calendar.dart';
import '../widgets/mood_widgets/mood_charts.dart';
import '../widgets/mood_widgets/diary_entry_dialog.dart';
import '../models/mood_entry.dart';

class MoodScreen extends StatefulWidget {
  const MoodScreen({super.key});

  @override
  State<MoodScreen> createState() => _MoodScreenState();
}

class _MoodScreenState extends State<MoodScreen> {
  DateTime _selectedCalendarDate = DateTime.now();
  int _selectedTab = 0;
  String? _selectedMood;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mood Tracker'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        actions: [
          // Diary button in app bar - UPDATED
          IconButton(
            icon: const Icon(Icons.book_outlined),
            onPressed: () {
              final provider = Provider.of<MoodProvider>(context, listen: false);
              final todayMoods = provider.getMoodsForDate(DateTime.now());
              final todayMood = todayMoods.isNotEmpty ? todayMoods.last : null;
              
              // Pass today's existing mood if available, otherwise null
              _showDiaryEntryDialog(context, todayMood);
            },
            tooltip: 'Write Diary Entry',
          ),
        ],
      ),
      body: Consumer<MoodProvider>(
        builder: (context, moodProvider, child) {
          if (moodProvider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          return Column(
            children: [
              // Today's mood section
              _buildTodayMoodSection(context, moodProvider),
              
              // Tab selector
              _buildTabSelector(),
              
              // Content based on selected tab
              Expanded(
                flex: 3,
                child: _buildTabContent(moodProvider),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTodayMoodSection(BuildContext context, MoodProvider provider) {
    final todayMoods = provider.getMoodsForDate(DateTime.now());
    final todayMood = todayMoods.isNotEmpty ? todayMoods.last : null;
    
    return Container(
      constraints: const BoxConstraints(maxHeight: 250),
      child: Card(
        margin: const EdgeInsets.all(16),
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  "How are you feeling today?",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.blueGrey,
                  ),
                ),
                const SizedBox(height: 16),
                MoodSelectorWidget(
                  onMoodSelected: (moodType) {
                    setState(() {
                      _selectedMood = moodType;
                    });
                    _logMood(context, moodType);
                  },
                  selectedMood: _selectedMood,
                ),
                if (todayMood != null) ...[
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: Color(MoodTypes.moods[todayMood.moodType]!['color']!).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Color(MoodTypes.moods[todayMood.moodType]!['color']!).withOpacity(0.3),
                            ),
                          ),
                          child: Text(
                            "Today's mood: ${MoodTypes.moods[todayMood.moodType]!['emoji']} ${todayMood.moodType}",
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: Color(MoodTypes.moods[todayMood.moodType]!['color']!),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Diary button for today's mood
                      IconButton(
                        icon: Icon(
                          (todayMood.diaryEntry != null && todayMood.diaryEntry!.isNotEmpty) 
                              ? Icons.book 
                              : Icons.book_outlined,
                          color: (todayMood.diaryEntry != null && todayMood.diaryEntry!.isNotEmpty) 
                              ? Colors.amber 
                              : Colors.grey,
                        ),
                        onPressed: () => _showDiaryEntryDialog(context, todayMood),
                        tooltip: (todayMood.diaryEntry != null && todayMood.diaryEntry!.isNotEmpty) 
                            ? 'Edit Diary Entry' 
                            : 'Add Diary Entry',
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTabSelector() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          _buildTab('Calendar', 0),
          _buildTab('Insights', 1),
          _buildTab('Diary', 2),
        ],
      ),
    );
  }

  Widget _buildTab(String title, int index) {
    final isSelected = _selectedTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedTab = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? Theme.of(context).primaryColor : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.grey[600],
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTabContent(MoodProvider provider) {
    switch (_selectedTab) {
      case 0:
        return MoodCalendarWidget(
          moods: provider.moods,
          selectedDate: _selectedCalendarDate,
          onDateSelected: (date) => setState(() => _selectedCalendarDate = date),
        );
      case 1:
        return MoodChartsWidget(moods: provider.moods);
      case 2:
        return _buildDiaryEntries(provider);
      default:
        return const SizedBox();
    }
  }

  Widget _buildDiaryEntries(MoodProvider provider) {
    final diaryEntries = provider.moods.where((mood) => 
      mood.diaryEntry != null && mood.diaryEntry!.isNotEmpty
    ).toList();
    
    if (diaryEntries.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.book_outlined, size: 64, color: Colors.grey[400]),
              const SizedBox(height: 16),
              const Text(
                'No diary entries yet',
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
              const SizedBox(height: 8),
              const Text(
                'Tap the book icon to write about your day',
                style: TextStyle(color: Colors.grey),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: () {
                  final todayMoods = provider.getMoodsForDate(DateTime.now());
                  final todayMood = todayMoods.isNotEmpty ? todayMoods.last : null;
                  _showDiaryEntryDialog(context, todayMood);
                },
                icon: const Icon(Icons.edit),
                label: const Text('Write First Entry'),
              ),
            ],
          ),
        ),
      );
    }
    
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: diaryEntries.length,
      itemBuilder: (context, index) {
        final mood = diaryEntries.reversed.toList()[index];
        final moodData = MoodTypes.moods[mood.moodType]!;
        
        return Dismissible(
          key: Key(mood.id),
          direction: DismissDirection.endToStart,
          background: Container(
            color: Colors.red,
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            child: const Icon(Icons.delete, color: Colors.white, size: 30),
          ),
          confirmDismiss: (direction) async {
            return await showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Delete Diary Entry?'),
                content: Text('Are you sure you want to delete "${mood.title ?? 'this diary entry'}"?'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: const Text('Cancel'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    style: TextButton.styleFrom(foregroundColor: Colors.red),
                    child: const Text('Delete'),
                  ),
                ],
              ),
            );
          },
          onDismissed: (direction) {
            _deleteDiaryEntry(context, mood);
          },
          child: Card(
            margin: const EdgeInsets.only(bottom: 12),
            elevation: 2,
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: Color(moodData['color']!).withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    moodData['emoji']!,
                    style: const TextStyle(fontSize: 20),
                  ),
                ),
              ),
              title: Text(
                mood.title ?? '${_formatDate(mood.date)} Reflections',
                style: const TextStyle(fontWeight: FontWeight.w600),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  Text(
                    mood.diaryEntry!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(
                        _formatDate(mood.date),
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '• ${mood.moodType}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(moodData['color']!),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () => _showDiaryDetail(context, mood),
              onLongPress: () => _showDeleteConfirmation(context, mood),
            ),
          ),
        );
      },
    );
  }

  void _showDiaryEntryDialog(BuildContext context, MoodEntry? existingEntry) {
    print('🔵 DIALOG OPENED - existingEntry: ${existingEntry?.id}');
    
    // Get today's mood to pass to the dialog
    final provider = Provider.of<MoodProvider>(context, listen: false);
    final todayMoods = provider.getMoodsForDate(DateTime.now());
    final todayMood = todayMoods.isNotEmpty ? todayMoods.last : null;
    final currentMoodType = todayMood?.moodType ?? 'calm';
    
    print('🎭 Current mood type: $currentMoodType');
    
    showDialog(
      context: context,
      builder: (context) => DiaryEntryDialog(
        existingEntry: existingEntry,
        currentMoodType: currentMoodType,
        onSave: (updatedEntry) {
          print('🟢 DIALOG onSave CALLED');
          print('📋 Existing Entry ID: ${existingEntry?.id}');
          print('🆕 Updated Entry ID: ${updatedEntry.id}');
          print('🎭 Updated Entry Mood: ${updatedEntry.moodType}');
          print('📖 Diary content: ${updatedEntry.diaryEntry != null ? "EXISTS (${updatedEntry.diaryEntry!.length} chars)" : "NULL"}');
          print('🏷️ Title: ${updatedEntry.title}');
          
          final provider = Provider.of<MoodProvider>(context, listen: false);
          
          if (existingEntry != null) {
            print('🔄 UPDATING existing entry');
            provider.updateMood(updatedEntry);
          } else {
            print('➕ ADDING new entry');
            provider.addMood(updatedEntry);
          }
          
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(existingEntry != null ? 'Diary updated!' : 'Diary entry saved!'),
              backgroundColor: Colors.green,
            ),
          );
          
          print('🎯 Dialog closing...');
        },
      ),
    );
  }

  void _showDiaryDetail(BuildContext context, MoodEntry mood) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        height: MediaQuery.of(context).size.height * 0.8,
        child: Column(
          children: [
            // Header
            Row(
              children: [
                Icon(Icons.book, color: Theme.of(context).primaryColor),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    mood.title ?? 'Diary Entry',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                // Edit button
                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () {
                    Navigator.pop(context);
                    _showDiaryEntryDialog(context, mood);
                  },
                ),
                // Delete button
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _showDeleteConfirmation(context, mood),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Color(MoodTypes.moods[mood.moodType]!['color']!).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${MoodTypes.moods[mood.moodType]!['emoji']} ${mood.moodType}',
                    style: TextStyle(
                      color: Color(MoodTypes.moods[mood.moodType]!['color']!),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  _formatDate(mood.date),
                  style: const TextStyle(color: Colors.grey),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Diary content
            Expanded(
              child: SingleChildScrollView(
                child: Text(
                  mood.diaryEntry!,
                  style: const TextStyle(fontSize: 16, height: 1.5),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, MoodEntry mood) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Diary Entry?'),
        content: Text('Are you sure you want to delete "${mood.title ?? 'this diary entry'}"? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              _deleteDiaryEntry(context, mood);
              Navigator.pop(context); // Close confirmation dialog
              Navigator.pop(context); // Close detail view
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _deleteDiaryEntry(BuildContext context, MoodEntry mood) {
    final provider = Provider.of<MoodProvider>(context, listen: false);
    
    print('🗑️ Deleting diary entry: ${mood.id}');
    
    // Create a new mood entry without diary content
    final updatedMood = MoodEntry(
      id: mood.id,
      moodType: mood.moodType,
      date: mood.date,
      note: mood.note,
      intensity: mood.intensity,
      tags: mood.tags,
      diaryEntry: null, // Remove diary content
      title: null, // Remove title
    );
    
    provider.updateMood(updatedMood);
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Diary entry deleted'),
        backgroundColor: Colors.red,
      ),
    );
  }

  void _logMood(BuildContext context, String moodType) {
    final provider = Provider.of<MoodProvider>(context, listen: false);
    final mood = MoodEntry(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      moodType: moodType,
      date: DateTime.now(),
    );
    provider.addMood(mood);
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Logged $moodType mood! ${MoodTypes.moods[moodType]!['emoji']}'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: Theme.of(context).primaryColor,
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    
    if (date.year == today.year && date.month == today.month && date.day == today.day) {
      return 'Today at ${_formatTime(date)}';
    } else if (date.year == yesterday.year && date.month == yesterday.month && date.day == yesterday.day) {
      return 'Yesterday at ${_formatTime(date)}';
    } else {
      return '${date.day}/${date.month}/${date.year} ${_formatTime(date)}';
    }
  }

  String _formatTime(DateTime date) {
    return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
} 