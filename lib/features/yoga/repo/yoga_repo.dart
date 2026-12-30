import 'package:dio/dio.dart';
import 'package:zemyora/features/yoga/model/yoga_booking_models.dart';
import 'package:zemyora/features/yoga/model/yoga_booking_options_model.dart';
import 'package:zemyora/features/yoga/model/yoga_home_model.dart';
import 'package:zemyora/features/yoga/model/yoga_video_stream_model.dart';
import 'package:zemyora/utils/api_helper.dart';
import 'package:zemyora/utils/urls.dart';

/// Repository handling Yoga recorded video streaming and practice progress APIs.
class YogaRepo {
  final Dio _dio = ApiHelper.dio;

  /// GET /api/v1/yoga/home/
  /// Fetches Yoga & Meditation dashboard data (explore counts, upcoming session, recommendations, wellness journey, continue watching).
  Future<YogaHomeResponse> getYogaHome() async {
    await ApiHelper.ensureAuthHeader();
    final res = await _dio.get<dynamic>(urlYogaHome);
    final map = res.data is Map
        ? Map<String, dynamic>.from(res.data as Map)
        : <String, dynamic>{};
    return YogaHomeResponse.fromJson(map);
  }

  /// GET /api/v1/yoga/videos/?level={all|beginner|intermediate|advanced}
  /// Fetches recorded yoga classes filtered by difficulty level and optional search query.
  Future<List<YogaRecordedClassItem>> getRecordedVideos({
    String level = 'all',
    String? search,
  }) async {
    await ApiHelper.ensureAuthHeader();
    final query = <String, dynamic>{
      'level': level.trim().isEmpty ? 'all' : level.trim().toLowerCase(),
      if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
    };
    final res = await _dio.get<dynamic>(
      urlYogaVideos,
      queryParameters: query,
    );
    final rawList = ApiHelper.extractList(res.data);
    return rawList
        .map<YogaRecordedClassItem>((e) => YogaRecordedClassItem.fromJson(e))
        .toList();
  }

  /// GET /api/v1/yoga/videos/{videoId}/
  /// Fetches full details and watch progress for a single recorded yoga video.
  Future<YogaRecordedClassItem> getRecordedVideoDetail(String videoId) async {
    await ApiHelper.ensureAuthHeader();
    final res = await _dio.get<dynamic>('$urlYogaVideos$videoId/');
    final map = res.data is Map
        ? Map<String, dynamic>.from(res.data as Map)
        : <String, dynamic>{};
    return YogaRecordedClassItem.fromJson(map);
  }

  /// GET /api/v1/yoga/videos/{videoId}/stream/
  /// Fetches the HLS/video stream URL and total duration in seconds for a recorded yoga class.
  Future<YogaVideoStreamModel> getVideoStream(String videoId) async {
    await ApiHelper.ensureAuthHeader();
    final res = await _dio.get<dynamic>('$urlYogaVideos$videoId/stream/');
    final map = res.data is Map
        ? Map<String, dynamic>.from(res.data as Map)
        : <String, dynamic>{};
    return YogaVideoStreamModel.fromJson(map);
  }

  /// POST /api/v1/yoga/videos/{videoId}/progress/
  /// Saves the user's watched seconds and completion status for a recorded yoga video.
  Future<YogaVideoProgressModel> updateVideoProgress({
    required String videoId,
    required int watchedSeconds,
    required bool completed,
  }) async {
    await ApiHelper.ensureAuthHeader();
    final res = await _dio.post<dynamic>(
      '$urlYogaVideos$videoId/progress/',
      data: {
        'watched_seconds': watchedSeconds,
        'completed': completed,
      },
    );
    final map = res.data is Map
        ? Map<String, dynamic>.from(res.data as Map)
        : <String, dynamic>{};
    return YogaVideoProgressModel.fromJson(map);
  }

  /// GET /api/v1/yoga/bookings/?tab={upcoming|completed|cancelled}
  /// Fetches live yoga class bookings filtered by the selected tab.
  Future<List<YogaBookingItem>> getYogaBookings({
    YogaBookingStatus? tab,
  }) async {
    await ApiHelper.ensureAuthHeader();
    final res = await _dio.get<dynamic>(
      urlYogaBookings,
      queryParameters: tab != null ? {'tab': tab.name} : null,
    );
    final rawList = ApiHelper.extractList(res.data);
    return rawList
        .map<YogaBookingItem>((e) => YogaBookingItem.fromJson(e))
        .toList();
  }

  /// POST /api/v1/yoga/bookings/{bookingId}/cancel/
  /// Cancels an upcoming live yoga class booking.
  Future<void> cancelYogaBooking(String bookingId) async {
    await ApiHelper.ensureAuthHeader();
    await _dio.post<dynamic>('$urlYogaBookings$bookingId/cancel/');
  }

  /// POST /api/v1/yoga/bookings/{bookingId}/join/
  /// Joins a live yoga class with recording consent and returns room/join token info.
  Future<YogaJoinRoomModel> joinYogaBooking({
    required String bookingId,
    required bool recordingConsent,
  }) async {
    await ApiHelper.ensureAuthHeader();
    final res = await _dio.post<dynamic>(
      '$urlYogaBookings$bookingId/join/',
      data: {'recording_consent': recordingConsent},
    );
    final map = res.data is Map
        ? Map<String, dynamic>.from(res.data as Map)
        : <String, dynamic>{};
    return YogaJoinRoomModel.fromJson(map);
  }

  /// GET /api/v1/yoga/live-sessions/?level={level}&session_format={GROUP|INDIVIDUAL}&date={YYYY-MM-DD}
  /// Fetches upcoming live yoga sessions filtered by optional level, search, session format, and date.
  Future<List<YogaLiveClassItem>> getLiveSessions({
    String? level,
    String? search,
    String? sessionFormat,
    String? date,
  }) async {
    await ApiHelper.ensureAuthHeader();
    final query = <String, dynamic>{
      if (level != null && level.isNotEmpty && level.toLowerCase() != 'all')
        'level': level.toLowerCase(),
      if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
      if (sessionFormat != null && sessionFormat.trim().isNotEmpty)
        'session_format': sessionFormat.trim().toUpperCase(),
      if (date != null && date.trim().isNotEmpty) 'date': date.trim(),
    };
    final res = await _dio.get<dynamic>(
      urlYogaLiveSessions,
      queryParameters: query.isEmpty ? null : query,
    );
    final rawList = ApiHelper.extractList(res.data);
    return rawList
        .map<YogaLiveClassItem>((e) => YogaLiveClassItem.fromJson(e))
        .toList();
  }

  /// GET /api/v1/yoga/live-sessions/{sessionId}/
  /// Fetches full class details for a single live yoga session.
  Future<YogaLiveClassItem> getLiveSessionDetail(String sessionId) async {
    await ApiHelper.ensureAuthHeader();
    final res = await _dio.get<dynamic>('$urlYogaLiveSessions$sessionId/');
    final map = res.data is Map
        ? Map<String, dynamic>.from(res.data as Map)
        : <String, dynamic>{};
    return YogaLiveClassItem.fromJson(map);
  }

  /// GET /api/v1/yoga/live-sessions/{sessionId}/booking-options/
  /// Fetches session types, dates, available time slots, and participants in a single call.
  Future<YogaBookingOptionsResponse> getLiveSessionBookingOptions({
    required String sessionId,
    String? sessionFormat,
    String? date,
  }) async {
    await ApiHelper.ensureAuthHeader();
    final query = <String, dynamic>{
      if (sessionFormat != null && sessionFormat.trim().isNotEmpty)
        'session_format': sessionFormat.trim().toUpperCase(),
      if (date != null && date.trim().isNotEmpty) 'date': date.trim(),
    };
    final res = await _dio.get<dynamic>(
      '$urlYogaLiveSessions$sessionId/booking-options/',
      queryParameters: query.isEmpty ? null : query,
    );
    final map = res.data is Map
        ? Map<String, dynamic>.from(res.data as Map)
        : <String, dynamic>{};
    return YogaBookingOptionsResponse.fromJson(map);
  }

  /// POST /api/v1/yoga/live-sessions/{sessionId}/book/
  /// Books and pays for a live yoga session and returns the created booking.
  Future<YogaBookingItem> bookLiveSession({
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
    final bookingMap = bookingRaw is Map
        ? Map<String, dynamic>.from(bookingRaw)
        : map;
    return YogaBookingItem.fromJson(bookingMap);
  }

  /// GET /api/v1/yoga/bookings/{bookingId}/
  /// Fetches full details for a single live yoga class booking.
  Future<YogaBookingItem> getYogaBookingDetail(String bookingId) async {
    await ApiHelper.ensureAuthHeader();
    final res = await _dio.get<dynamic>('$urlYogaBookings$bookingId/');
    final map = res.data is Map
        ? Map<String, dynamic>.from(res.data as Map)
        : <String, dynamic>{};
    return YogaBookingItem.fromJson(map);
  }

  /// GET /api/v1/yoga/bookings/{bookingId}/waiting-room/
  /// Polls the current waiting room status (`coach_joined`, `patient_joined`, `can_start`).
  Future<YogaWaitingRoomModel> getWaitingRoomStatus(String bookingId) async {
    await ApiHelper.ensureAuthHeader();
    final res = await _dio.get<dynamic>(
      '$urlYogaBookings$bookingId/waiting-room/',
    );
    final map = res.data is Map
        ? Map<String, dynamic>.from(res.data as Map)
        : <String, dynamic>{};
    return YogaWaitingRoomModel.fromJson(map);
  }

  /// POST /api/v1/yoga/bookings/{bookingId}/waiting-room/
  /// Joins or polls the live yoga/meditation waiting room status (`action`: `JOIN` / `LEAVE`).
  Future<YogaWaitingRoomModel> waitingRoomAction({
    required String bookingId,
    String action = 'JOIN',
  }) async {
    await ApiHelper.ensureAuthHeader();
    final res = await _dio.post<dynamic>(
      '$urlYogaBookings$bookingId/waiting-room/',
      data: {'action': action},
    );
    final map = res.data is Map
        ? Map<String, dynamic>.from(res.data as Map)
        : <String, dynamic>{};
    return YogaWaitingRoomModel.fromJson(map);
  }
}
