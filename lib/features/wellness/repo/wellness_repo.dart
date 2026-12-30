import 'package:dio/dio.dart';
import 'package:zemyora/features/wellness/model/daily_practice_model.dart';
import 'package:zemyora/features/wellness/model/daily_routine_model.dart';
import 'package:zemyora/features/wellness/model/prakriti_model.dart';
import 'package:zemyora/features/wellness/model/weekly_report_model.dart';
import 'package:zemyora/features/wellness/model/wellness_enrollment_model.dart';
import 'package:zemyora/features/wellness/model/wellness_progress_log_model.dart';
import 'package:zemyora/utils/api_helper.dart';
import 'package:zemyora/utils/urls.dart';

/// Repository handling Wellness & Prakriti assessment APIs.
class WellnessRepo {
  final Dio _dio = ApiHelper.dio;

  /// GET /api/v1/health-records/prakriti/questionnaire/
  /// Fetches the active Prakriti assessment questionnaire and its ordered questions/options.
  Future<PrakritiQuestionnaireModel> getPrakritiQuestionnaire() async {
    await ApiHelper.ensureAuthHeader();
    final res = await _dio.get<dynamic>(urlPrakritiQuestionnaire);
    final map = res.data is Map
        ? Map<String, dynamic>.from(res.data as Map)
        : <String, dynamic>{};
    return PrakritiQuestionnaireModel.fromJson(map);
  }

  /// POST /api/v1/health-records/prakriti/assessments/
  /// Submits the user's selected Prakriti answers and returns the computed assessment result.
  Future<PrakritiAssessmentResultModel> submitPrakritiAssessment(
    List<Map<String, int>> answers,
  ) async {
    await ApiHelper.ensureAuthHeader();
    final res = await _dio.post<dynamic>(
      urlPrakritiAssessments,
      data: {'answers': answers},
    );
    final map = res.data is Map
        ? Map<String, dynamic>.from(res.data as Map)
        : <String, dynamic>{};
    return PrakritiAssessmentResultModel.fromJson(map);
  }

  /// GET /api/v1/wellness/daily-routine/
  /// Fetches today's daily wellness routine checklist and completion counts.
  Future<DailyRoutineResponseModel> getDailyRoutine() async {
    await ApiHelper.ensureAuthHeader();
    final res = await _dio.get<dynamic>(urlDailyRoutine);
    final map = res.data is Map
        ? Map<String, dynamic>.from(res.data as Map)
        : <String, dynamic>{};
    return DailyRoutineResponseModel.fromJson(map);
  }

  /// POST /api/v1/wellness/daily-routine/{taskId}/complete/
  /// Marks a daily routine task as completed or incomplete and returns the updated task.
  Future<DailyRoutineTaskItem?> toggleDailyRoutineTask({
    required int taskId,
    required bool isCompleted,
  }) async {
    await ApiHelper.ensureAuthHeader();
    final res = await _dio.post<dynamic>(
      '$urlDailyRoutine$taskId/complete/',
      data: {'is_completed': isCompleted},
    );
    if (res.data is Map) {
      return DailyRoutineTaskItem.fromJson(
        Map<String, dynamic>.from(res.data as Map),
      );
    }
    return null;
  }

  /// GET /api/v1/wellness/enrollments/
  /// Fetches the user's enrolled wellness programmes, including personalised diet plans.
  Future<List<WellnessEnrollmentModel>> getWellnessEnrollments() async {
    await ApiHelper.ensureAuthHeader();
    final res = await _dio.get<dynamic>(urlWellnessEnrollments);
    final rawList = ApiHelper.extractList(res.data);
    return rawList
        .map<WellnessEnrollmentModel>(
          (e) => WellnessEnrollmentModel.fromJson(e),
        )
        .toList();
  }

  /// GET /api/v1/wellness/daily-practice/?day={day}
  /// Fetches the user's daily practice schedule, day-by-day activities, and programme progress.
  Future<DailyPracticeResponseModel> getDailyPractice({int? day}) async {
    await ApiHelper.ensureAuthHeader();
    final res = await _dio.get<dynamic>(
      urlDailyPractice,
      queryParameters: day != null ? {'day': day} : null,
    );
    final map = res.data is Map
        ? Map<String, dynamic>.from(res.data as Map)
        : <String, dynamic>{};
    return DailyPracticeResponseModel.fromJson(map);
  }

  /// GET /api/v1/wellness/progress-logs/
  /// Fetches the user's weight history and wellness progress log entries.
  Future<List<WellnessProgressLogModel>> getProgressLogs() async {
    await ApiHelper.ensureAuthHeader();
    final res = await _dio.get<dynamic>(urlWellnessProgressLogs);
    final rawList = ApiHelper.extractList(res.data);
    return rawList
        .map<WellnessProgressLogModel>(
          (e) => WellnessProgressLogModel.fromJson(e),
        )
        .toList();
  }

  /// POST /api/v1/wellness/progress-logs/
  /// Saves a new weight entry (`weight_kg` and `logged_date` in YYYY-MM-DD format).
  Future<WellnessProgressLogModel> logWeight({
    required double weightKg,
    required String loggedDate,
  }) async {
    await ApiHelper.ensureAuthHeader();
    final res = await _dio.post<dynamic>(
      urlWellnessProgressLogs,
      data: {
        'weight_kg': weightKg,
        'logged_date': loggedDate,
      },
    );
    final map = res.data is Map
        ? Map<String, dynamic>.from(res.data as Map)
        : <String, dynamic>{};
    return WellnessProgressLogModel.fromJson(map);
  }

  /// GET /api/v1/wellness/weekly-reports/
  /// Fetches the user's weekly wellness summaries, averages, and recommendations.
  Future<List<WeeklyWellnessReportModel>> getWeeklyReports() async {
    await ApiHelper.ensureAuthHeader();
    final res = await _dio.get<dynamic>(urlWellnessWeeklyReports);
    final rawList = ApiHelper.extractList(res.data);
    return rawList
        .map<WeeklyWellnessReportModel>(
          (e) => WeeklyWellnessReportModel.fromJson(e),
        )
        .toList();
  }
}
