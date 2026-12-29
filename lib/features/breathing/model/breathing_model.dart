class BreathingExerciseItem {
  final String id;
  final String title;
  final String subtitle;
  final String durationLabel;
  final int durationSeconds;
  final String level;
  final String description;

  const BreathingExerciseItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.durationLabel,
    required this.durationSeconds,
    required this.level,
    required this.description,
  });

  static const List<BreathingExerciseItem> defaults = [
    BreathingExerciseItem(
      id: 'gentle_breathing',
      title: 'Gentle breathing',
      subtitle: '3 min • Self-guided',
      durationLabel: '3 minutes',
      durationSeconds: 180,
      level: 'Beginner',
      description:
          'A calm, slow breathing rhythm to settle your nervous system and ease tension.',
    ),
    BreathingExerciseItem(
      id: 'nadi_shodhana',
      title: 'Nadi Shodhana',
      subtitle: '5 min • Alternate nostril',
      durationLabel: '5 minutes',
      durationSeconds: 300,
      level: 'Intermediate',
      description:
          'Traditional Ayurvedic alternate-nostril breathing to balance energy channels.',
    ),
    BreathingExerciseItem(
      id: 'evening_calm_breath',
      title: 'Evening calm breath',
      subtitle: '4 min • Sleep prep',
      durationLabel: '4 minutes',
      durationSeconds: 240,
      level: 'Beginner',
      description:
          'Extended exhalation breathing to prepare your body and mind for restful sleep.',
    ),
  ];
}
