import 'package:flutter/material.dart';
import '../../models/mood_entry.dart';

class MoodSelectorWidget extends StatelessWidget {
  final Function(String) onMoodSelected;
  final String? selectedMood;

  const MoodSelectorWidget({
    super.key,
    required this.onMoodSelected,
    this.selectedMood,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: MoodTypes.moods.entries.map((mood) {
            final isSelected = selectedMood == mood.key;
            final moodColor = Color(mood.value['color']);
            
            return GestureDetector(
              onTap: () => onMoodSelected(mood.key),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isSelected ? moodColor.withOpacity(0.15) : Colors.grey[50],
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected ? moodColor : Colors.grey[300]!,
                    width: isSelected ? 2 : 1,
                  ),
                  boxShadow: isSelected ? [
                    BoxShadow(
                      color: moodColor.withOpacity(0.2),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    )
                  ] : [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.1),
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    )
                  ],
                ),
                child: Column(
                  children: [
                    Text(
                      mood.value['emoji'],
                      style: const TextStyle(fontSize: 28),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      mood.key,
                      style: TextStyle(
                        color: isSelected ? moodColor : Colors.black87,
                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
        if (selectedMood != null) ...[
          Text(
            "Selected: ${MoodTypes.moods[selectedMood]!['emoji']} $selectedMood",
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Colors.blueGrey,
            ),
          ),
        ],
      ],
    );
  }
}