class YogaSessionItem {
  final String id;
  final String title;
  final String instructor;
  final String category;
  final String durationLabel;
  final String level;
  final String doshaTag;
  final bool isLive;
  final String scheduleLabel;
  final String description;
  bool isSaved;

  YogaSessionItem({
    required this.id,
    required this.title,
    required this.instructor,
    required this.category,
    required this.durationLabel,
    required this.level,
    required this.doshaTag,
    this.isLive = false,
    this.scheduleLabel = 'On-demand',
    required this.description,
    this.isSaved = false,
  });
}
