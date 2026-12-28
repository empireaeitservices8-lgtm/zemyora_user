class DietMealItem {
  final String title;
  final String description;
  final String time;

  const DietMealItem({
    required this.title,
    required this.description,
    required this.time,
  });

  factory DietMealItem.fromJson(Map<String, dynamic> json) {
    return DietMealItem(
      title: (json['title'] ?? json['meal_type'] ?? json['name'] ?? 'Meal')
          .toString(),
      description:
          (json['description'] ?? json['items'] ?? json['details'] ?? '')
              .toString(),
      time: (json['time'] ?? json['scheduled_time'] ?? '').toString(),
    );
  }
}
