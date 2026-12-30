import 'package:dio/dio.dart';
import 'package:zemyora/features/breathing/model/breathing_model.dart';
import 'package:zemyora/features/yoga/model/yoga_video_stream_model.dart';
import 'package:zemyora/features/yoga/repo/yoga_repo.dart';
import 'package:zemyora/utils/api_helper.dart';
import 'package:zemyora/utils/urls.dart';

/// Repository handling Breathing Exercises (BREATHWORK) APIs.
/// Delegates shared `/api/v1/yoga/videos/{id}/progress/` to [YogaRepo].
class BreathingRepo {
  final Dio _dio = ApiHelper.dio;
  final YogaRepo _yogaRepo = YogaRepo();

  /// GET /api/v1/yoga/videos/?category=BREATHWORK
  /// Fetches the list of guided breathing exercises.
  Future<List<BreathingExerciseItem>> getBreathingExercises() async {
    await ApiHelper.ensureAuthHeader();
    final res = await _dio.get<dynamic>(
      urlYogaVideos,
      queryParameters: const {'category': 'BREATHWORK'},
    );
    final rawList = ApiHelper.extractList(res.data);
    return rawList
        .map<BreathingExerciseItem>((e) => BreathingExerciseItem.fromJson(e))
        .toList();
  }

  /// GET /api/v1/yoga/videos/{videoId}/
  /// Fetches full details and progress for a single breathing exercise.
  Future<BreathingExerciseItem> getBreathingExerciseDetail(
    String videoId,
  ) async {
    await ApiHelper.ensureAuthHeader();
    final res = await _dio.get<dynamic>('$urlYogaVideos$videoId/');
    final map = res.data is Map
        ? Map<String, dynamic>.from(res.data as Map)
        : <String, dynamic>{};
    return BreathingExerciseItem.fromJson(map);
  }

  /// POST /api/v1/yoga/videos/{videoId}/progress/
  /// Delegates to [YogaRepo.updateVideoProgress] to mark a breathing exercise completed.
  Future<YogaVideoProgressModel> completeBreathingExercise({
    required String videoId,
    required int watchedSeconds,
    bool completed = true,
  }) =>
      _yogaRepo.updateVideoProgress(
        videoId: videoId,
        watchedSeconds: watchedSeconds,
        completed: completed,
      );
}
