class DailyRoutineItem {
  final String id;
  final String title;
  final String defaultStatus;
  bool isCompleted;

  DailyRoutineItem({
    required this.id,
    required this.title,
    required this.defaultStatus,
    this.isCompleted = false,
  });

  String get statusLabel => isCompleted ? 'Done' : defaultStatus;

  factory DailyRoutineItem.fromJson(Map<String, dynamic> json) {
    final completed = json['is_completed'] == true ||
        json['completed'] == true ||
        json['status']?.toString().toUpperCase() == 'COMPLETED';
    final rawStatus = json['action_label']?.toString() ??
        json['status_label']?.toString() ??
        'Start';
    return DailyRoutineItem(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? json['name'] ?? 'Wellness task').toString(),
      defaultStatus: rawStatus,
      isCompleted: completed,
    );
  }
}

class HomeDashboardModel {
  final String greeting;
  final String userName;
  final int unreadNotifications;
  final List<DailyRoutineItem> dailyRoutine;

  const HomeDashboardModel({
    required this.greeting,
    required this.userName,
    required this.unreadNotifications,
    required this.dailyRoutine,
  });

  factory HomeDashboardModel.fromJson(Map<String, dynamic> data) {
    String greeting = 'Good morning';
    String userName = '';

    final rawGreeting = data['greeting']?.toString();
    if (rawGreeting != null && rawGreeting.isNotEmpty) {
      if (rawGreeting.contains(',')) {
        final pieces = rawGreeting.split(',');
        greeting = pieces.first.trim();
        final afterComma = pieces.sublist(1).join(',').trim();
        if (afterComma.isNotEmpty) userName = afterComma;
      } else {
        greeting = rawGreeting;
      }
    }

    final userMap = data['user'] is Map
        ? Map<String, dynamic>.from(data['user'] as Map)
        : data['patient'] is Map
            ? Map<String, dynamic>.from(data['patient'] as Map)
            : null;
    final apiName = (userMap?['full_name'] ??
            userMap?['name'] ??
            data['user_name'] ??
            data['full_name'])
        ?.toString();
    if (apiName != null && apiName.isNotEmpty) {
      userName = apiName;
    }

    final unread = data['unread_notifications_count'] ??
        data['unread_notifications'] ??
        0;
    final unreadCount = unread is num
        ? unread.toInt()
        : int.tryParse(unread.toString()) ?? 0;

    final routineRaw = data['daily_routine'] ??
        data['today_routine'] ??
        data['routine_tasks'];
    List<dynamic> taskList = [];
    if (routineRaw is List) {
      taskList = routineRaw;
    } else if (routineRaw is Map && routineRaw['tasks'] is List) {
      taskList = routineRaw['tasks'] as List;
    }
    final routine = taskList
        .whereType<Map>()
        .map((e) => DailyRoutineItem.fromJson(Map<String, dynamic>.from(e)))
        .toList();

    return HomeDashboardModel(
      greeting: greeting,
      userName: userName,
      unreadNotifications: unreadCount,
      dailyRoutine: routine,
    );
  }
}
