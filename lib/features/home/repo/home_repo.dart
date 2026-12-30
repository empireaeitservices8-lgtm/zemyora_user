import 'package:dio/dio.dart';
import 'package:zemyora/features/home/model/home_dashboard_model.dart';
import 'package:zemyora/features/wellness/repo/wellness_repo.dart';
import 'package:zemyora/helpers/sp_helper.dart';
import 'package:zemyora/utils/api_helper.dart';
import 'package:zemyora/utils/sp_keys.dart' as sp_keys;
import 'package:zemyora/utils/urls.dart';

/// Repository handling Home dashboard, greeting profile, and daily routine APIs.
class HomeRepo {
  final Dio _dio = ApiHelper.dio;
  final WellnessRepo _wellnessRepo = WellnessRepo();

  /// GET /api/v1/dashboard/
  /// Fetches Home screen summary data (greeting, unread notifications, daily routine).
  Future<HomeDashboardModel> getDashboard() async {
    await ApiHelper.ensureAuthHeader();
    final res = await _dio.get<dynamic>(urlDashboard);
    final map = res.data is Map
        ? Map<String, dynamic>.from(res.data as Map)
        : <String, dynamic>{};
    return HomeDashboardModel.fromJson(map);
  }

  /// GET /api/v1/accounts/me/
  /// Fetches the authenticated user's profile to cache `patient_profile_id` and display name.
  Future<Map<String, dynamic>> getMyProfile() async {
    await ApiHelper.ensureAuthHeader();
    final res = await _dio.get<dynamic>(urlAccountsMe);
    if (res.data is Map) {
      final map = Map<String, dynamic>.from(res.data as Map);
      final pp = map['patient_profile'];
      if (pp is Map && pp['id'] != null) {
        await SpHelper.saveString(
          sp_keys.keyPatientProfileId,
          pp['id'].toString(),
        );
      }
      final fullName = (map['full_name'] ?? map['name'])?.toString();
      if (fullName != null && fullName.isNotEmpty) {
        await SpHelper.saveString(sp_keys.keyUserName, fullName);
      }
      return map;
    }
    return {};
  }

  /// POST /api/v1/wellness/daily-routine/{taskId}/complete/
  /// Delegates to [WellnessRepo.toggleDailyRoutineTask] to avoid duplicating the routine API.
  Future<void> toggleDailyRoutineTask({
    required String taskId,
    required bool isCompleted,
  }) async {
    final parsedId = int.tryParse(taskId);
    if (parsedId != null) {
      await _wellnessRepo.toggleDailyRoutineTask(
        taskId: parsedId,
        isCompleted: isCompleted,
      );
      return;
    }
    await ApiHelper.ensureAuthHeader();
    await _dio.post<dynamic>(
      '$urlDailyRoutine$taskId/complete/',
      data: {'is_completed': isCompleted},
    );
  }
}
