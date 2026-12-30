class BreathingExerciseItem {
  final String id;
  final String title;
  final String subtitle;
  final String durationLabel;
  final int durationSeconds;
  final String level;
  final String description;
  final int? routineTaskId;
  final String thumbnailUrl;
  final bool hasAccess;
  final int watchedSeconds;
  final int progressPercent;
  final bool isCompleted;

  const BreathingExerciseItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.durationLabel,
    required this.durationSeconds,
    required this.level,
    required this.description,
    this.routineTaskId,
    this.thumbnailUrl = '',
    this.hasAccess = true,
    this.watchedSeconds = 0,
    this.progressPercent = 0,
    this.isCompleted = false,
  });

  static String _titleCase(String raw, {String fallback = 'Beginner'}) {
    final v = raw.trim();
    if (v.isEmpty) return fallback;
    return '${v[0].toUpperCase()}${v.substring(1).toLowerCase()}';
  }

  factory BreathingExerciseItem.fromJson(Map<String, dynamic> json) {
    final durSec = int.tryParse('${json['duration_seconds'] ?? 180}') ?? 180;
    final mins = durSec > 0 ? (durSec / 60).round().clamp(1, 180) : 3;
    final yogaType =
        (json['yoga_type'] ?? 'Self-guided').toString().trim();
    final typeLabel = yogaType.isEmpty ? 'Self-guided' : yogaType;

    return BreathingExerciseItem(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? 'Breathing exercise').toString().trim(),
      subtitle: '$mins min • $typeLabel',
      durationLabel: mins == 1 ? '1 minute' : '$mins minutes',
      durationSeconds: durSec,
      level: _titleCase((json['level'] ?? '').toString()),
      description: (json['description'] ?? '').toString().trim(),
      thumbnailUrl: (json['thumbnail_url'] ?? '').toString().trim(),
      hasAccess: json['has_access'] != false,
      watchedSeconds: int.tryParse('${json['watched_seconds'] ?? 0}') ?? 0,
      progressPercent: int.tryParse('${json['progress_percent'] ?? 0}') ?? 0,
      isCompleted: json['is_completed'] == true,
    );
  }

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
