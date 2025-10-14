import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/mood_entry.dart';
import '../../providers/mood_provider.dart';

class DiaryEntryDialog extends StatefulWidget {
  final MoodEntry? existingEntry;
  final String currentMoodType;
  final Function(MoodEntry) onSave;

  const DiaryEntryDialog({
    super.key,
    this.existingEntry,
    required this.currentMoodType,
    required this.onSave,
  });

  @override
  State<DiaryEntryDialog> createState() => _DiaryEntryDialogState();
}

class _DiaryEntryDialogState extends State<DiaryEntryDialog> {
  final _titleController = TextEditingController();
  final _diaryController = TextEditingController();
  bool _isDiaryEmpty = true;

  @override
  void initState() {
    super.initState();
    
    print('🆕 DiaryEntryDialog initState - existingEntry: ${widget.existingEntry?.id}');
    print('🎭 Current mood type: ${widget.currentMoodType}');
    
    // Pre-fill if editing existing entry
    if (widget.existingEntry != null) {
      _titleController.text = widget.existingEntry!.title ?? '';
      _diaryController.text = widget.existingEntry!.diaryEntry ?? '';
      _isDiaryEmpty = _diaryController.text.trim().isEmpty;
      print('📝 Pre-filled with existing data, diary empty: $_isDiaryEmpty');
    } else {
      // Auto-generate title for new entries
      final now = DateTime.now();
      final weekdays = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
      _titleController.text = '${weekdays[now.weekday - 1]} Reflections';
      _isDiaryEmpty = true;
      print('📝 Auto-generated title: ${_titleController.text}');
    }

    // Add listeners to update state when text changes
    _diaryController.addListener(_updateButtonState);
  }

  void _updateButtonState() {
    final newState = _diaryController.text.trim().isEmpty;
    if (newState != _isDiaryEmpty) {
      setState(() {
        _isDiaryEmpty = newState;
      });
      print('🔄 Button state updated - diary empty: $_isDiaryEmpty');
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _diaryController.removeListener(_updateButtonState);
    _diaryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    print('🏗️ Building DiaryEntryDialog - diary empty: $_isDiaryEmpty');
    
    return Dialog(
      insetPadding: const EdgeInsets.all(20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        constraints: const BoxConstraints(maxHeight: 600),
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.book_outlined, color: Colors.white),
                  const SizedBox(width: 12),
                  Text(
                    widget.existingEntry != null ? 'Edit Diary Entry' : 'Write About Your Day',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            
            // Content
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Mood indicator
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: Color(MoodTypes.moods[widget.currentMoodType]!['color']!).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: Color(MoodTypes.moods[widget.currentMoodType]!['color']!).withOpacity(0.3),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              MoodTypes.moods[widget.currentMoodType]!['emoji']!,
                              style: const TextStyle(fontSize: 16),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Current mood: ${widget.currentMoodType}',
                              style: TextStyle(
                                fontSize: 14,
                                color: Color(MoodTypes.moods[widget.currentMoodType]!['color']!),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      // Title field
                      TextField(
                        controller: _titleController,
                        decoration: const InputDecoration(
                          labelText: 'Title (optional)',
                          border: OutlineInputBorder(),
                          hintText: 'e.g., Great day at work, Relaxing weekend...',
                        ),
                        maxLength: 50,
                      ),
                      const SizedBox(height: 16),
                      
                      // Diary entry field
                      TextField(
                        controller: _diaryController,
                        maxLines: 12,
                        maxLength: 2000,
                        decoration: const InputDecoration(
                          labelText: 'How was your day?',
                          border: OutlineInputBorder(),
                          hintText: 'Write about your thoughts, experiences, or anything you want to remember...',
                          alignLabelWithHint: true,
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      // Writing prompts
                      _buildWritingPrompts(),
                    ],
                  ),
                ),
              ),
            ),
            
            // Buttons - FIXED VERSION
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: Colors.grey[300]!),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        print('❌ Cancel button pressed');
                        Navigator.pop(context);
                      },
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isDiaryEmpty
                          ? null
                          : () {
                              print('💾 Save button pressed - diary not empty');
                              _saveEntry();
                            },
                      child: const Text('Save Entry'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWritingPrompts() {
    final prompts = [
      'What was the highlight of your day?',
      'What are you grateful for today?',
      'What challenged you today?',
      'What did you learn today?',
      'How could you make tomorrow better?',
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Need inspiration?',
          style: TextStyle(fontWeight: FontWeight.w600, color: Colors.blueGrey),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: prompts.map((prompt) {
            return GestureDetector(
              onTap: () {
                print('💡 Prompt tapped: $prompt');
                final currentText = _diaryController.text;
                final newText = currentText.isEmpty 
                    ? prompt 
                    : '$currentText\n\n$prompt';
                _diaryController.text = newText;
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.blue[100]!),
                ),
                child: Text(
                  prompt,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.blue[800],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  void _saveEntry() {
    print('🚀 _saveEntry() CALLED!');
    print('📝 Diary text: "${_diaryController.text}"');
    print('📝 Diary text length: ${_diaryController.text.length}');
    print('📖 Title text: "${_titleController.text}"');
    
    if (_diaryController.text.trim().isEmpty) {
      print('❌ Diary text is empty - not saving');
      return;
    }

    MoodEntry updatedEntry;
    
    if (widget.existingEntry != null) {
      // Scenario 1: Editing existing entry
      print('🔄 Updating existing mood entry');
      updatedEntry = MoodEntry(
        id: widget.existingEntry!.id,
        moodType: widget.existingEntry!.moodType,
        date: widget.existingEntry!.date,
        note: widget.existingEntry!.note,
        intensity: widget.existingEntry!.intensity,
        tags: widget.existingEntry!.tags,
        diaryEntry: _diaryController.text.trim(),
        title: _titleController.text.trim().isEmpty ? null : _titleController.text.trim(),
      );
    } else {
      // Scenario 2: New diary entry - try to use today's existing mood
      final provider = Provider.of<MoodProvider>(context, listen: false);
      final todayMoods = provider.getMoodsForDate(DateTime.now());
      final todayMood = todayMoods.isNotEmpty ? todayMoods.last : null;
      
      if (todayMood != null) {
        // Use today's existing mood and add diary to it
        print('📅 Adding diary to today\'s existing mood');
        updatedEntry = MoodEntry(
          id: todayMood.id, // Use existing mood ID
          moodType: todayMood.moodType, // Use existing mood type
          date: todayMood.date, // Use existing date
          note: todayMood.note,
          intensity: todayMood.intensity,
          tags: todayMood.tags,
          diaryEntry: _diaryController.text.trim(),
          title: _titleController.text.trim().isEmpty ? null : _titleController.text.trim(),
        );
      } else {
        // No existing mood today - create a new mood with diary
        print('🆕 Creating new mood with diary entry');
        updatedEntry = MoodEntry(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          moodType: widget.currentMoodType,
          date: DateTime.now(),
          diaryEntry: _diaryController.text.trim(),
          title: _titleController.text.trim().isEmpty ? null : _titleController.text.trim(),
        );
      }
    }

    print('✅ Entry created:');
    print('   ID: ${updatedEntry.id}');
    print('   Mood: ${updatedEntry.moodType}');
    print('   Diary: ${updatedEntry.diaryEntry != null ? "EXISTS" : "NULL"}');
    
    widget.onSave(updatedEntry);
    Navigator.pop(context);
  }
}