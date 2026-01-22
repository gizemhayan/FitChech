import 'package:flutter/material.dart';
import 'package:fitcheck/domain/entities/clothing_item.dart';

/// Mood bazlı kombin seçici widget
class MoodSelectorWidget extends StatefulWidget {
  final Function(ClothingOccasion) onMoodSelected;
  
  const MoodSelectorWidget({
    super.key,
    required this.onMoodSelected,
  });

  @override
  State<MoodSelectorWidget> createState() => _MoodSelectorWidgetState();
}

class _MoodSelectorWidgetState extends State<MoodSelectorWidget> {
  ClothingOccasion? selectedMood;

  final List<MoodOption> moods = [
    MoodOption(
      occasion: ClothingOccasion.sports,
      icon: Icons.sports_tennis,
      label: 'Spor',
      color: Colors.orange,
    ),
    MoodOption(
      occasion: ClothingOccasion.work,
      icon: Icons.business_center,
      label: 'İş',
      color: Colors.blue,
    ),
    MoodOption(
      occasion: ClothingOccasion.party,
      icon: Icons.celebration,
      label: 'Şık',
      color: Colors.purple,
    ),
    MoodOption(
      occasion: ClothingOccasion.casual,
      icon: Icons.weekend,
      label: 'Rahat',
      color: Colors.green,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Bugün nasıl hissediyorsun?',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: moods.map((mood) {
              final isSelected = selectedMood == mood.occasion;
              return GestureDetector(
                onTap: () {
                  setState(() {
                    selectedMood = mood.occasion;
                  });
                  widget.onMoodSelected(mood.occasion);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? mood.color
                        : mood.color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: mood.color,
                      width: isSelected ? 3 : 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: mood.color.withValues(alpha: isSelected ? 0.4 : 0.2),
                        blurRadius: isSelected ? 12 : 6,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Icon(
                        mood.icon,
                        color: isSelected ? Colors.white : mood.color,
                        size: 32,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        mood.label,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: isSelected ? Colors.white : mood.color,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class MoodOption {
  final ClothingOccasion occasion;
  final IconData icon;
  final String label;
  final Color color;

  MoodOption({
    required this.occasion,
    required this.icon,
    required this.label,
    required this.color,
  });
}
