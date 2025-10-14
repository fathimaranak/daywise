import 'package:flutter/material.dart';
import '../models/mood_entry.dart';
import '../services/mood_service.dart';

class MoodProvider with ChangeNotifier {
  final MoodService _moodService;
  
  List<MoodEntry> _moods = [];
  bool _isLoading = false;
  
  List<MoodEntry> get moods => _moods;
  bool get isLoading => _isLoading;

  MoodProvider(this._moodService) {
    loadMoods();
  }

  Future<void> loadMoods() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      _moods = await _moodService.getMoods();
      print('✅ PROVIDER: Loaded ${_moods.length} moods');
    } catch (e) {
      print('❌ PROVIDER: Error loading moods: $e');
      debugPrint('Error loading moods: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addMood(MoodEntry mood) async {
    print('➕ PROVIDER: addMood called - ID: ${mood.id}');
    print('   Diary entry: ${mood.diaryEntry != null ? "EXISTS (${mood.diaryEntry!.length} chars)" : "NULL"}');
    print('   Title: ${mood.title}');
    print('   Mood type: ${mood.moodType}');
    
    try {
      await _moodService.addMood(mood);
      _moods.add(mood);
      print('✅ PROVIDER: Mood added successfully - Total moods: ${_moods.length}');
      notifyListeners();
      
      // Verify the mood was added
      final addedMood = _moods.firstWhere((m) => m.id == mood.id);
      print('🔍 PROVIDER: Verification - Added mood diary: ${addedMood.diaryEntry != null ? "EXISTS" : "NULL"}');
    } catch (e) {
      print('❌ PROVIDER: Error adding mood: $e');
      debugPrint('Error adding mood: $e');
    }
  }

  // ADD THIS METHOD - Required for diary updates
  Future<void> updateMood(MoodEntry updatedMood) async {
    print('🔄 PROVIDER: updateMood called - ID: ${updatedMood.id}');
    print('   Diary entry: ${updatedMood.diaryEntry != null ? "EXISTS (${updatedMood.diaryEntry!.length} chars)" : "NULL"}');
    print('   Title: ${updatedMood.title}');
    
    try {
      await _moodService.updateMood(updatedMood);
      final index = _moods.indexWhere((mood) => mood.id == updatedMood.id);
      print('   Found index: $index');
      
      if (index != -1) {
        _moods[index] = updatedMood;
        print('✅ PROVIDER: Mood updated successfully at index $index');
        notifyListeners();
        
        // Verify the update
        final updated = _moods[index];
        print('🔍 PROVIDER: Verification - Updated mood diary: ${updated.diaryEntry != null ? "EXISTS" : "NULL"}');
      } else {
        print('❌ PROVIDER: Mood not found in list - adding as new');
        _moods.add(updatedMood);
        notifyListeners();
      }
    } catch (e) {
      print('❌ PROVIDER: Error updating mood: $e');
      debugPrint('Error updating mood: $e');
    }
  }

  Future<void> deleteMood(String id) async {
    print('🗑️ PROVIDER: deleteMood called - ID: $id');
    try {
      await _moodService.deleteMood(id);
      _moods.removeWhere((mood) => mood.id == id);
      print('✅ PROVIDER: Mood deleted successfully');
      notifyListeners();
    } catch (e) {
      print('❌ PROVIDER: Error deleting mood: $e');
      debugPrint('Error deleting mood: $e');
    }
  }

  List<MoodEntry> getMoodsForDate(DateTime date) {
    final moodsForDate = _moods.where((mood) =>
      mood.date.year == date.year &&
      mood.date.month == date.month &&
      mood.date.day == date.day
    ).toList();
    
    print('📅 PROVIDER: getMoodsForDate - Found ${moodsForDate.length} moods for ${date.toString()}');
    return moodsForDate;
  }

  // Helper method to check if a mood has diary entry
  bool hasDiaryEntry(String moodId) {
    final mood = _moods.firstWhere((m) => m.id == moodId, orElse: () => MoodEntry(id: '', moodType: 'calm', date: DateTime.now()));
    final hasEntry = mood.diaryEntry != null && mood.diaryEntry!.isNotEmpty;
    print('📖 PROVIDER: hasDiaryEntry for $moodId - $hasEntry');
    return hasEntry;
  }

  // Get all diary entries
  List<MoodEntry> getDiaryEntries() {
    final diaryEntries = _moods.where((mood) => 
      mood.diaryEntry != null && mood.diaryEntry!.isNotEmpty
    ).toList();
    
    print('📚 PROVIDER: getDiaryEntries - Found ${diaryEntries.length} diary entries');
    return diaryEntries;
  }
}