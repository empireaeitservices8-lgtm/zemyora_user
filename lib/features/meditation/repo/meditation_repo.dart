import 'package:dio/dio.dart';
import 'package:zemyora/features/meditation/model/meditation_models.dart';
import 'package:zemyora/features/yoga/model/yoga_booking_options_model.dart';
import 'package:zemyora/features/yoga/model/yoga_video_stream_model.dart';
import 'package:zemyora/features/yoga/repo/yoga_repo.dart';
import 'package:zemyora/utils/api_helper.dart';
import 'package:zemyora/utils/urls.dart';

/// Repository handling Meditation home, live session, booking, and recording APIs.
/// Delegates shared `/api/v1/yoga/` booking, waiting-room, and join endpoints to [YogaRepo].
class MeditationRepo {
  final Dio _dio = ApiHelper.dio;
  final YogaRepo _yogaRepo = YogaRepo();

  /// GET /api/v1/yoga/meditation/home/
  /// Fetches the user's next booked meditation session and recommended recorded meditations.
  Future<MeditationHomeResponse> getMeditationHome() async {
    await ApiHelper.ensureAuthHeader();
    final res = await _dio.get<dynamic>(urlMeditationHome);
    final map = res.data is Map
        ? Map<String, dynamic>.from(res.data as Map)
        : <String, dynamic>{};
    return MeditationHomeResponse.fromJson(map);
  }

  /// GET /api/v1/yoga/live-sessions/?category=MEDITATION&level={all|beginner|intermediate|advanced}
  /// Fetches upcoming live meditation sessions filtered by level and optional search query.
  Future<List<MeditationLiveSessionItem>> getLiveMeditationSessions({
    String level = 'all',
    String? search,
  }) async {
    await ApiHelper.ensureAuthHeader();
    final query = <String, dynamic>{
      'category': 'MEDITATION',
      'level': level.trim().isEmpty ? 'all' : level.trim().toLowerCase(),
      if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
    };
    final res = await _dio.get<dynamic>(
      urlYogaLiveSessions,
      queryParameters: query,
    );
    final rawList = ApiHelper.extractList(res.data);
    return rawList
        .map<MeditationLiveSessionItem>(
          (e) => MeditationLiveSessionItem.fromJson(e),
        )
        .toList();
  }

  /// GET /api/v1/yoga/live-sessions/{sessionId}/
  /// Fetches full details for a single live meditation session.
  Future<MeditationLiveSessionItem> getLiveMeditationSessionDetail(
    String sessionId,
  ) async {
    await ApiHelper.ensureAuthHeader();
    final res = await _dio.get<dynamic>('$urlYogaLiveSessions$sessionId/');
    final map = res.data is Map
        ? Map<String, dynamic>.from(res.data as Map)
        : <String, dynamic>{};
    return MeditationLiveSessionItem.fromJson(map);
  }

  /// GET /api/v1/yoga/live-sessions/{sessionId}/booking-options/
  /// Delegates to [YogaRepo.getLiveSessionBookingOptions].
  Future<YogaBookingOptionsResponse> getBookingOptions({
    required String sessionId,
    String? sessionFormat,
    String? date,
  }) =>
      _yogaRepo.getLiveSessionBookingOptions(
        sessionId: sessionId,
        sessionFormat: sessionFormat,
        date: date,
      );

  /// POST /api/v1/yoga/live-sessions/{sessionId}/book/
  /// Books and pays for a live meditation session and returns the confirmed booking.
  Future<MeditationBookingItem> bookLiveSession({
    required String sessionId,
    int? patientProfileId,
    required String paymentMethod,
    bool recordingConsent = true,
  }) async {
    await ApiHelper.ensureAuthHeader();
    final body = <String, dynamic>{
      if (patientProfileId != null) 'patient_profile_id': patientProfileId,
      'payment_method': paymentMethod,
      'recording_consent': recordingConsent,
    };
    final res = await _dio.post<dynamic>(
      '$urlYogaLiveSessions$sessionId/book/',
      data: body,
    );
    final map = res.data is Map
        ? Map<String, dynamic>.from(res.data as Map)
        : <String, dynamic>{};
    final bookingRaw = map['booking'];
    final bookingMap =
        bookingRaw is Map ? Map<String, dynamic>.from(bookingRaw) : map;
    return MeditationBookingItem.fromJson(bookingMap);
  }

  /// GET /api/v1/yoga/videos/?category=MEDITATION
  /// Fetches recorded meditation videos with optional search filter.
  Future<List<MeditationRecordedItem>> getRecordedMeditations({
    String? search,
  }) async {
    await ApiHelper.ensureAuthHeader();
    final query = <String, dynamic>{
      'category': 'MEDITATION',
      if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
    };
    final res = await _dio.get<dynamic>(
      urlYogaVideos,
      queryParameters: query,
    );
    final rawList = ApiHelper.extractList(res.data);
    return rawList
        .map<MeditationRecordedItem>((e) => MeditationRecordedItem.fromJson(e))
        .toList();
  }

  /// GET /api/v1/yoga/videos/{videoId}/
  /// Fetches full details and watch progress for a single recorded meditation video.
  Future<MeditationRecordedItem> getRecordedMeditationDetail(
    String videoId,
  ) async {
    await ApiHelper.ensureAuthHeader();
    final res = await _dio.get<dynamic>('$urlYogaVideos$videoId/');
    final map = res.data is Map
        ? Map<String, dynamic>.from(res.data as Map)
        : <String, dynamic>{};
    return MeditationRecordedItem.fromJson(map);
  }

  /// GET /api/v1/yoga/bookings/?tab={upcoming|completed|cancelled}
  /// Fetches the user's meditation session bookings filtered by tab.
  Future<List<MeditationBookingItem>> getMeditationBookings({
    MeditationBookingStatus? tab,
  }) async {
    await ApiHelper.ensureAuthHeader();
    final res = await _dio.get<dynamic>(
      urlYogaBookings,
      queryParameters: tab != null ? {'tab': tab.name} : null,
    );
    final rawList = ApiHelper.extractList(res.data);
    return rawList
        .map<MeditationBookingItem>((e) => MeditationBookingItem.fromJson(e))
        .toList();
  }

  /// GET /api/v1/yoga/bookings/{bookingId}/
  /// Fetches full details for a single meditation booking.
  Future<MeditationBookingItem> getMeditationBookingDetail(
    String bookingId,
  ) async {
    await ApiHelper.ensureAuthHeader();
    final res = await _dio.get<dynamic>('$urlYogaBookings$bookingId/');
    final map = res.data is Map
        ? Map<String, dynamic>.from(res.data as Map)
        : <String, dynamic>{};
    return MeditationBookingItem.fromJson(map);
  }

  /// POST /api/v1/yoga/bookings/{bookingId}/cancel/
  /// Cancels an upcoming meditation session booking and returns the updated status/refund map.
  Future<Map<String, dynamic>> cancelMeditationBooking(String bookingId) async {
    await ApiHelper.ensureAuthHeader();
    final res = await _dio.post<dynamic>('$urlYogaBookings$bookingId/cancel/');
    return res.data is Map
        ? Map<String, dynamic>.from(res.data as Map)
        : <String, dynamic>{};
  }

  /// POST /api/v1/yoga/bookings/{bookingId}/join/
  /// Delegates to [YogaRepo.joinYogaBooking].
  Future<YogaJoinRoomModel> joinMeditationBooking({
    required String bookingId,
    required bool recordingConsent,
  }) =>
      _yogaRepo.joinYogaBooking(
        bookingId: bookingId,
        recordingConsent: recordingConsent,
      );

  /// GET /api/v1/yoga/bookings/{bookingId}/waiting-room/
  /// Delegates to [YogaRepo.getWaitingRoomStatus].
  Future<YogaWaitingRoomModel> getWaitingRoomStatus(String bookingId) =>
      _yogaRepo.getWaitingRoomStatus(bookingId);

  /// POST /api/v1/yoga/bookings/{bookingId}/waiting-room/
  /// Delegates to [YogaRepo.waitingRoomAction].
  Future<YogaWaitingRoomModel> waitingRoomAction({
    required String bookingId,
    String action = 'JOIN',
  }) =>
      _yogaRepo.waitingRoomAction(bookingId: bookingId, action: action);

  /// POST /api/v1/yoga/bookings/{bookingId}/end/
  /// Ends an active live meditation session and returns attendance and duration summary.
  Future<Map<String, dynamic>> endMeditationSession(String bookingId) async {
    await ApiHelper.ensureAuthHeader();
    final res = await _dio.post<dynamic>('$urlYogaBookings$bookingId/end/');
    return res.data is Map
        ? Map<String, dynamic>.from(res.data as Map)
        : <String, dynamic>{};
  }
}
