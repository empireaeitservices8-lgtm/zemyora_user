import 'package:zemyora/providers/view_model.dart';

class DailyRoutineItem {
  final String title;
  final String defaultStatus;
  bool isCompleted;

  DailyRoutineItem({
    required this.title,
    required this.defaultStatus,
    this.isCompleted = false,
  });

  String get statusLabel => isCompleted ? 'Done' : defaultStatus;
}

class HomeViewModel extends ViewModel {
  String userName = 'Anaya';
  String userInitials = 'AM';
  bool hasUnreadNotifications = true;

  final List<DailyRoutineItem> dailyRoutine = [
    DailyRoutineItem(
      title: 'Morning breathing',
      defaultStatus: 'Start',
      isCompleted: true,
    ),
    DailyRoutineItem(
      title: 'Gentle yoga',
      defaultStatus: 'Start',
      isCompleted: false,
    ),
    DailyRoutineItem(
      title: 'Evening meditation',
      defaultStatus: 'Later',
      isCompleted: false,
    ),
  ];

  int get completedRoutineCount =>
      dailyRoutine.where((item) => item.isCompleted).length;

  int get totalRoutineCount => dailyRoutine.length;

  double get routineProgress => totalRoutineCount == 0
      ? 0
      : completedRoutineCount / totalRoutineCount;

  String get routineCountLabel => '$completedRoutineCount of $totalRoutineCount';

  void toggleRoutineItem(int index) {
    if (index < 0 || index >= dailyRoutine.length) return;
    dailyRoutine[index].isCompleted = !dailyRoutine[index].isCompleted;
    notifyListeners();
  }

  void clearNotificationBadge() {
    if (!hasUnreadNotifications) return;
    hasUnreadNotifications = false;
    notifyListeners();
  }
}
