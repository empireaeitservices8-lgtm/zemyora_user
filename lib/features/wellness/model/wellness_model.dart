class AyurvedaRitualItem {
  final String id;
  final String title;
  final String timeOfDay;
  final String benefit;
  bool isCompleted;

  AyurvedaRitualItem({
    required this.id,
    required this.title,
    required this.timeOfDay,
    required this.benefit,
    this.isCompleted = false,
  });
}

class WellnessPlanItem {
  final String id;
  final String title;
  final String duration;
  final String focus;
  final String summary;

  const WellnessPlanItem({
    required this.id,
    required this.title,
    required this.duration,
    required this.focus,
    required this.summary,
  });
}
