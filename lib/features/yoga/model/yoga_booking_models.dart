import 'package:intl/intl.dart';
import 'package:zemyora/features/yoga/model/yoga_video_stream_model.dart';

class YogaLiveClassItem {
  final String id;
  final String title;
  final String instructor;
  final String dateLabel;
  final String timeLabel;
  final String durationLabel;
  final String level;
  final int feeInr;
  final String description;
  final bool isBooked;

  const YogaLiveClassItem({
    required this.id,
    required this.title,
    required this.instructor,
    required this.dateLabel,
    required this.timeLabel,
    required this.durationLabel,
    required this.level,
    required this.feeInr,
    required this.description,
    this.isBooked = false,
  });

  static String _titleCase(String raw, {String fallback = 'Beginner'}) {
    final v = raw.trim();
    if (v.isEmpty) return fallback;
    return '${v[0].toUpperCase()}${v.substring(1).toLowerCase()}';
  }

  factory YogaLiveClassItem.fromJson(
    Map<String, dynamic> json, {
    bool isBooked = false,
  }) {
    final startRaw = (json['scheduled_start_at'] ?? '').toString();
    final startDt = DateTime.tryParse(startRaw)?.toLocal();
    final dateLabel = startDt != null
        ? DateFormat('EEE, d MMM yyyy').format(startDt)
        : '-';
    final timeLabel = startDt != null
        ? '${DateFormat('h:mm a').format(startDt)} IST'
        : '-';
    final durMin = int.tryParse('${json['duration_minutes'] ?? 0}') ?? 0;
    final priceDouble =
        double.tryParse('${json['display_price'] ?? json['price_inr'] ?? 0}') ??
            0;

    return YogaLiveClassItem(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? 'Yoga class').toString().trim(),
      instructor: (json['instructor_name'] ?? 'Instructor').toString().trim(),
      dateLabel: dateLabel,
      timeLabel: timeLabel,
      durationLabel: durMin > 0 ? '$durMin min' : '30 min',
      level: _titleCase((json['level'] ?? '').toString()),
      feeInr: priceDouble.round(),
      description: (json['description'] ?? '').toString().trim(),
      isBooked: isBooked,
    );
  }

  static const List<YogaLiveClassItem> defaults = [
    YogaLiveClassItem(
      id: 'gentle_morning_yoga',
      title: 'Gentle Morning Yoga',
      instructor: 'Anjali Menon',
      dateLabel: 'Fri, 25 Dec 2026',
      timeLabel: '7:00 AM IST',
      durationLabel: '30 min',
      level: 'Beginner',
      feeInr: 199,
      description:
          'A gentle morning flow to awaken joints, ease stiffness, and cultivate steady breath.',
    ),
    YogaLiveClassItem(
      id: 'morning_hatha_yoga',
      title: 'Morning Hatha Yoga',
      instructor: 'Anjali Menon',
      dateLabel: 'Fri, 25 Dec 2026',
      timeLabel: '9:00 AM IST',
      durationLabel: '45 min',
      level: 'Beginner',
      feeInr: 199,
      description:
          'Foundational Hatha postures focused on alignment, balance, and mindful breathing.',
      isBooked: true,
    ),
    YogaLiveClassItem(
      id: 'full_body_stretch',
      title: 'Full Body Stretch',
      instructor: 'Arjun Nair',
      dateLabel: 'Sun, 27 Dec 2026',
      timeLabel: '5:30 PM IST',
      durationLabel: '40 min',
      level: 'Intermediate',
      feeInr: 249,
      description:
          'Deep mobility and restorative lengthening for spine, hips, and shoulders.',
    ),
  ];
}

enum YogaBookingStatus { upcoming, completed, cancelled }

class YogaBookingItem {
  final String apiId;
  final String bookingId;
  final YogaLiveClassItem yogaClass;
  final String sessionType;
  final String participant;
  final int? patientProfileId;
  final YogaBookingStatus status;
  final bool isReadyToJoin;
  final bool hasRecording;
  final YogaJoinRoomModel? agoraSession;

  const YogaBookingItem({
    this.apiId = '',
    required this.bookingId,
    required this.yogaClass,
    required this.sessionType,
    required this.participant,
    this.patientProfileId,
    required this.status,
    this.isReadyToJoin = false,
    this.hasRecording = false,
    this.agoraSession,
  });

  static YogaBookingStatus _parseStatus(
    String bookingStatus,
    String sessionStatus,
  ) {
    final b = bookingStatus.trim().toUpperCase();
    final s = sessionStatus.trim().toUpperCase();
    if (b == 'CANCELLED' || b == 'CANCELED' || b == 'REFUNDED') {
      return YogaBookingStatus.cancelled;
    }
    if (b == 'COMPLETED' || b == 'ATTENDED' || s == 'COMPLETED') {
      return YogaBookingStatus.completed;
    }
    return YogaBookingStatus.upcoming;
  }

  factory YogaBookingItem.fromJson(Map<String, dynamic> json) {
    final sessionRaw = json['session'];
    final sessionMap = sessionRaw is Map
        ? Map<String, dynamic>.from(sessionRaw)
        : <String, dynamic>{};
    final bookingStatus = (json['status'] ?? 'CONFIRMED').toString();
    final sessionStatus = (sessionMap['status'] ?? 'SCHEDULED').toString();
    final parsedStatus = _parseStatus(bookingStatus, sessionStatus);
    final formatRaw =
        (sessionMap['session_format'] ?? 'GROUP').toString().toUpperCase();
    final sessionType =
        formatRaw == 'GROUP' ? 'Group class' : '1-on-1 class';

    return YogaBookingItem(
      apiId: (json['id'] ?? '').toString(),
      bookingId: (json['booking_code'] ?? json['id'] ?? '').toString(),
      yogaClass: YogaLiveClassItem.fromJson(
        sessionMap,
        isBooked: parsedStatus == YogaBookingStatus.upcoming,
      ),
      sessionType: sessionType,
      participant: (json['patient_name'] ?? 'Myself').toString().trim(),
      patientProfileId: int.tryParse('${json['patient_profile'] ?? ''}'),
      status: parsedStatus,
      isReadyToJoin: sessionStatus.toUpperCase() == 'LIVE' ||
          bookingStatus.toUpperCase() == 'READY_TO_JOIN',
      hasRecording: sessionMap['is_recorded'] == true,
    );
  }

  static List<YogaBookingItem> get defaults => [
        YogaBookingItem(
          bookingId: 'ZY-201226',
          yogaClass: YogaLiveClassItem.defaults[0],
          sessionType: 'Group class',
          participant: 'Anaya Menon',
          status: YogaBookingStatus.upcoming,
          isReadyToJoin: true,
        ),
        YogaBookingItem(
          bookingId: 'ZY-201228',
          yogaClass: YogaLiveClassItem.defaults[1],
          sessionType: 'Group class',
          participant: 'Anaya Menon',
          status: YogaBookingStatus.upcoming,
        ),
        YogaBookingItem(
          bookingId: 'ZY-191220',
          yogaClass: YogaLiveClassItem.defaults[1],
          sessionType: 'Group class',
          participant: 'Anaya Menon',
          status: YogaBookingStatus.completed,
          hasRecording: true,
        ),
        YogaBookingItem(
          bookingId: 'ZY-181215',
          yogaClass: YogaLiveClassItem.defaults[0],
          sessionType: 'Group class',
          participant: 'Anaya Menon',
          status: YogaBookingStatus.cancelled,
        ),
      ];
}

class YogaRecordedClassItem {
  final String id;
  final String title;
  final String instructor;
  final String durationLabel;
  final String level;
  final double progress;
  final String description;
  final String thumbnailUrl;
  final String videoUrl;
  final int durationSeconds;
  final int watchedSeconds;
  final bool isCompleted;

  const YogaRecordedClassItem({
    required this.id,
    required this.title,
    required this.instructor,
    required this.durationLabel,
    required this.level,
    required this.progress,
    required this.description,
    this.thumbnailUrl = '',
    this.videoUrl = '',
    this.durationSeconds = 0,
    this.watchedSeconds = 0,
    this.isCompleted = false,
  });

  static String _titleCase(String raw, {String fallback = 'Beginner'}) {
    final v = raw.trim();
    if (v.isEmpty) return fallback;
    return '${v[0].toUpperCase()}${v.substring(1).toLowerCase()}';
  }

  factory YogaRecordedClassItem.fromJson(Map<String, dynamic> json) {
    final durSec = int.tryParse('${json['duration_seconds'] ?? 0}') ?? 0;
    final durMin = durSec > 0 ? (durSec / 60).round() : 30;
    final progressPct =
        double.tryParse('${json['progress_percent'] ?? 0}') ?? 0;
    final isCompleted = json['is_completed'] == true;
    final progress = isCompleted
        ? 1.0
        : (progressPct / 100.0).clamp(0.0, 1.0);

    return YogaRecordedClassItem(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? 'Yoga recording').toString().trim(),
      instructor: (json['instructor_name'] ?? 'Instructor').toString().trim(),
      durationLabel: '$durMin min',
      level: _titleCase((json['level'] ?? '').toString()),
      progress: progress,
      description: (json['description'] ?? '').toString().trim(),
      thumbnailUrl: (json['thumbnail_url'] ?? '').toString().trim(),
      videoUrl: (json['video_url'] ?? '').toString().trim(),
      durationSeconds: durSec,
      watchedSeconds: int.tryParse('${json['watched_seconds'] ?? 0}') ?? 0,
      isCompleted: isCompleted,
    );
  }

  static const List<YogaRecordedClassItem> defaults = [
    YogaRecordedClassItem(
      id: 'rec_hatha',
      title: 'Morning Hatha Yoga',
      instructor: 'Anjali Menon',
      durationLabel: '45 min',
      level: 'Beginner',
      progress: 0.35,
      description:
          'A guided Hatha practice with gentle movements, steady breathing, and relaxation.',
    ),
    YogaRecordedClassItem(
      id: 'rec_gentle',
      title: 'Gentle Morning Yoga',
      instructor: 'Anjali Menon',
      durationLabel: '30 min',
      level: 'Beginner',
      progress: 1.0,
      description:
          'Slow-paced morning sequence to gently wake up the body.',
    ),
    YogaRecordedClassItem(
      id: 'rec_stretch',
      title: 'Full Body Stretch',
      instructor: 'Arjun Nair',
      durationLabel: '40 min',
      level: 'Intermediate',
      progress: 0.65,
      description:
          'Release tightness across back, hips, and shoulders at your own pace.',
    ),
  ];
}
