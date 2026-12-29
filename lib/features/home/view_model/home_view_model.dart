import 'package:flutter/foundation.dart';
import 'package:zemyora/features/home/model/home_dashboard_model.dart';
import 'package:zemyora/features/home/repo/home_repo.dart';
import 'package:zemyora/helpers/sp_helper.dart';
import 'package:zemyora/providers/view_model.dart';
import 'package:zemyora/utils/api_helper.dart';
import 'package:zemyora/utils/sp_keys.dart' as sp_keys;

export 'package:zemyora/features/home/model/home_dashboard_model.dart';

/// ViewModel for Home View Model in the Home Dashboard feature.
/// Uses APIs: GET /api/v1/dashboard/, POST /api/v1/wellness/daily-routine/{id}/complete/, GET /api/v1/accounts/me/.
class HomeViewModel extends ViewModel {
  final HomeRepo _repo = HomeRepo();

  String _greeting = 'Good morning';
  String _userName = '';
  int _unreadNotifications = 0;
  bool _isLoadingDashboard = true;
  String? _errorMessage;
  List<DailyRoutineItem> _dailyRoutine = [];

  HomeViewModel() {
    loadDashboard();
  }

  String get greeting => _greeting;
  String get userName => _userName;
  int get unreadNotificationsCount => _unreadNotifications;
  bool get hasUnreadNotifications => _unreadNotifications > 0;
  bool get isLoadingDashboard => _isLoadingDashboard;
  String? get errorMessage => _errorMessage;
  List<DailyRoutineItem> get dailyRoutine => _dailyRoutine;

  String get greetingHeadline =>
      _userName.isNotEmpty ? '$_greeting, $_userName' : _greeting;

  String get userInitials {
    final parts = _userName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'Z';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  int get completedRoutineCount =>
      _dailyRoutine.where((item) => item.isCompleted).length;

  int get totalRoutineCount => _dailyRoutine.length;

  double get routineProgress =>
      totalRoutineCount == 0 ? 0 : completedRoutineCount / totalRoutineCount;

  String get routineCountLabel => '$completedRoutineCount of $totalRoutineCount';

  /// Handles loadDashboard by calling GET /api/v1/dashboard/, GET /api/v1/accounts/me/.
  Future<void> loadDashboard() async {
    _isLoadingDashboard = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final cachedName = await SpHelper.getString(sp_keys.keyUserName);
      if (cachedName != null && cachedName.isNotEmpty && _userName.isEmpty) {
        _userName = cachedName;
      }

      final dashboard = await _repo.getDashboard();
      _greeting = dashboard.greeting;
      if (dashboard.userName.isNotEmpty) {
        _userName = dashboard.userName;
        await SpHelper.saveString(sp_keys.keyUserName, dashboard.userName);
      }

      if (_userName.isEmpty) {
        final me = await _repo.getMyProfile();
        final meName = (me['full_name'] ?? me['name'])?.toString();
        if (meName != null && meName.isNotEmpty) {
          _userName = meName;
        }
      }

      _unreadNotifications = dashboard.unreadNotifications;
      _dailyRoutine = dashboard.dailyRoutine;
    } catch (e) {
      _errorMessage = ApiHelper.extractError(
        e,
        fallback: 'Failed to load dashboard.',
      );
      debugPrint('HomeViewModel.loadDashboard error: $_errorMessage');
    } finally {
      _isLoadingDashboard = false;
      notifyListeners();
    }
  }

  /// Handles toggleRoutineItem by calling POST /api/v1/wellness/daily-routine/{id}/complete/.
  Future<void> toggleRoutineItem(int index) async {
    if (index < 0 || index >= _dailyRoutine.length) return;
    final item = _dailyRoutine[index];
    final nextVal = !item.isCompleted;
    item.isCompleted = nextVal;
    notifyListeners();

    if (item.id.isNotEmpty) {
      try {
        await _repo.toggleDailyRoutineTask(
          taskId: item.id,
          isCompleted: nextVal,
        );
      } catch (e) {
        item.isCompleted = !nextVal;
        notifyListeners();
        debugPrint('Failed to toggle routine task: $e');
      }
    }
  }

  void clearNotificationBadge() {
    if (_unreadNotifications == 0) return;
    _unreadNotifications = 0;
    notifyListeners();
  }
}
