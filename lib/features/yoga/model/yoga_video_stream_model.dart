import 'package:zemyora/helpers/url_helpers.dart';

/// Response model for GET /api/v1/yoga/videos/{id}/stream/.
class YogaVideoStreamModel {
  final int videoId;
  final String videoUrl;
  final String streamUrl;
  final int durationSeconds;

  const YogaVideoStreamModel({
    this.videoId = 0,
    this.videoUrl = '',
    this.streamUrl = '',
    this.durationSeconds = 0,
  });

  /// Resolves relative media paths against the app base URL, preferring `video_url`.
  String get resolvedStreamUrl {
    final raw = (videoUrl.trim().isNotEmpty ? videoUrl : streamUrl).trim();
    if (raw.isEmpty) return '';
    if (raw.startsWith('http://') || raw.startsWith('https://')) return raw;
    final base = UrlHelpers.baseURL.endsWith('/')
        ? UrlHelpers.baseURL.substring(0, UrlHelpers.baseURL.length - 1)
        : UrlHelpers.baseURL;
    return raw.startsWith('/') ? '$base$raw' : '$base/$raw';
  }

  factory YogaVideoStreamModel.fromJson(Map<String, dynamic> json) {
    return YogaVideoStreamModel(
      videoId: int.tryParse('${json['video_id'] ?? json['id'] ?? 0}') ?? 0,
      videoUrl: (json['video_url'] ?? '').toString().trim(),
      streamUrl: (json['stream_url'] ?? '').toString().trim(),
      durationSeconds: int.tryParse('${json['duration_seconds'] ?? 0}') ?? 0,
    );
  }
}

/// Response model for POST /api/v1/yoga/videos/{id}/progress/.
class YogaVideoProgressModel {
  final int id;
  final int watchedSeconds;
  final bool completed;
  final String videoTitle;
  final String instructorName;
  final int durationSeconds;

  const YogaVideoProgressModel({
    this.id = 0,
    this.watchedSeconds = 0,
    this.completed = false,
    this.videoTitle = '',
    this.instructorName = '',
    this.durationSeconds = 0,
  });

  factory YogaVideoProgressModel.fromJson(Map<String, dynamic> json) {
    final videoRaw = json['video'];
    final videoMap =
        videoRaw is Map ? Map<String, dynamic>.from(videoRaw) : const {};
    return YogaVideoProgressModel(
      id: int.tryParse('${json['id'] ?? 0}') ?? 0,
      watchedSeconds: int.tryParse('${json['watched_seconds'] ?? 0}') ?? 0,
      completed: json['completed'] == true,
      videoTitle: (videoMap['title'] ?? '').toString(),
      instructorName: (videoMap['instructor_name'] ?? '').toString(),
      durationSeconds:
          int.tryParse('${videoMap['duration_seconds'] ?? 0}') ?? 0,
    );
  }
}

/// Response model for POST /api/v1/yoga/bookings/{id}/join/ and POST /api/v1/appointments/{id}/join/.
class YogaJoinRoomModel {
  final int bookingId;
  final int sessionId;
  final String provider;
  final String appId;
  final String roomId;
  final int uid;
  final String joinUrl;
  final String token;
  final int expiresInSeconds;

  const YogaJoinRoomModel({
    this.bookingId = 0,
    this.sessionId = 0,
    this.provider = '',
    this.appId = '',
    this.roomId = '',
    this.uid = 0,
    this.joinUrl = '',
    this.token = '',
    this.expiresInSeconds = 3600,
  });

  factory YogaJoinRoomModel.fromJson(Map<String, dynamic> json) {
    return YogaJoinRoomModel(
      bookingId:
          int.tryParse('${json['booking_id'] ?? json['appointment_id'] ?? 0}') ??
              0,
      sessionId: int.tryParse('${json['session_id'] ?? 0}') ?? 0,
      provider: (json['provider'] ?? '').toString().trim(),
      appId: (json['app_id'] ?? '').toString().trim(),
      roomId: (json['channel_name'] ?? json['room_id'] ?? '').toString().trim(),
      uid: int.tryParse('${json['uid'] ?? 0}') ?? 0,
      joinUrl: (json['join_url'] ?? '').toString().trim(),
      token: (json['token'] ?? '').toString().trim(),
      expiresInSeconds:
          int.tryParse('${json['expires_in_seconds'] ?? 3600}') ?? 3600,
    );
  }
}

/// Response model for POST /api/v1/yoga/bookings/{id}/waiting-room/.
class YogaWaitingRoomModel {
  final int bookingId;
  final int sessionId;
  final String title;
  final String sessionStatus;
  final bool coachJoined;
  final String coachName;
  final String coachAvatarUrl;
  final bool patientJoined;
  final String patientName;
  final bool canStart;
  final bool notificationSent;
  final YogaJoinRoomModel? agora;

  const YogaWaitingRoomModel({
    this.bookingId = 0,
    this.sessionId = 0,
    this.title = '',
    this.sessionStatus = 'SCHEDULED',
    this.coachJoined = false,
    this.coachName = '',
    this.coachAvatarUrl = '',
    this.patientJoined = false,
    this.patientName = '',
    this.canStart = false,
    this.notificationSent = false,
    this.agora,
  });

  factory YogaWaitingRoomModel.fromJson(Map<String, dynamic> json) {
    final coachRaw = json['coach'];
    final coachMap =
        coachRaw is Map ? Map<String, dynamic>.from(coachRaw) : const {};
    final patientRaw = json['patient'];
    final patientMap =
        patientRaw is Map ? Map<String, dynamic>.from(patientRaw) : const {};
    final agoraRaw = json['agora'];

    return YogaWaitingRoomModel(
      bookingId: int.tryParse('${json['booking_id'] ?? 0}') ?? 0,
      sessionId: int.tryParse('${json['session_id'] ?? 0}') ?? 0,
      title: (json['title'] ?? '').toString().trim(),
      sessionStatus:
          (json['session_status'] ?? 'SCHEDULED').toString().toUpperCase(),
      coachJoined: json['coach_joined'] == true,
      coachName: (coachMap['full_name'] ?? '').toString().trim(),
      coachAvatarUrl: (coachMap['avatar_url'] ?? '').toString().trim(),
      patientJoined: json['patient_joined'] == true,
      patientName: (patientMap['full_name'] ?? '').toString().trim(),
      canStart: json['can_start'] == true,
      notificationSent: json['notification_sent'] == true,
      agora: agoraRaw is Map
          ? YogaJoinRoomModel.fromJson(Map<String, dynamic>.from(agoraRaw))
          : null,
    );
  }
}
