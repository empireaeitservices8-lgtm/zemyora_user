import 'package:intl/intl.dart';
import 'package:zemyora/features/yoga/model/yoga_booking_models.dart';

/// Response model for GET /api/v1/yoga/home/.
class YogaHomeResponse {
  final String greetingName;
  final YogaExploreCounts exploreCounts;
  final YogaUpcomingSessionSummary? upcomingSession;
  final List<YogaRecommendedItem> recommendedForYou;
  final YogaWellnessJourneySummary? wellnessJourney;
  final YogaRecordedClassItem? continueWatching;

  const YogaHomeResponse({
    this.greetingName = '',
    this.exploreCounts = const YogaExploreCounts(),
    this.upcomingSession,
    this.recommendedForYou = const [],
    this.wellnessJourney,
    this.continueWatching,
  });

  String get initials {
    final parts = greetingName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'Z';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  factory YogaHomeResponse.fromJson(Map<String, dynamic> json) {
    final countsRaw = json['explore_counts'];
    final upcomingRaw = json['upcoming_session'];
    final recRaw = json['recommended_for_you'];
    final journeyRaw = json['wellness_journey'];
    final continueRaw = json['continue_watching'];

    return YogaHomeResponse(
      greetingName: (json['greeting_name'] ?? '').toString().trim(),
      exploreCounts: countsRaw is Map
          ? YogaExploreCounts.fromJson(Map<String, dynamic>.from(countsRaw))
          : const YogaExploreCounts(),
      upcomingSession: upcomingRaw is Map
          ? YogaUpcomingSessionSummary.fromJson(
              Map<String, dynamic>.from(upcomingRaw),
            )
          : null,
      recommendedForYou: recRaw is List
          ? recRaw
              .whereType<Map>()
              .map(
                (e) =>
                    YogaRecommendedItem.fromJson(Map<String, dynamic>.from(e)),
              )
              .toList()
          : const [],
      wellnessJourney: journeyRaw is Map
          ? YogaWellnessJourneySummary.fromJson(
              Map<String, dynamic>.from(journeyRaw),
            )
          : null,
      continueWatching: continueRaw is Map
          ? YogaRecordedClassItem.fromJson(
              Map<String, dynamic>.from(continueRaw),
            )
          : null,
    );
  }
}

class YogaExploreCounts {
  final int liveYoga;
  final int recordedClasses;
  final int meditation;
  final int breathing;

  const YogaExploreCounts({
    this.liveYoga = 0,
    this.recordedClasses = 0,
    this.meditation = 0,
    this.breathing = 0,
  });

  factory YogaExploreCounts.fromJson(Map<String, dynamic> json) {
    return YogaExploreCounts(
      liveYoga: int.tryParse('${json['live_yoga'] ?? 0}') ?? 0,
      recordedClasses: int.tryParse('${json['recorded_classes'] ?? 0}') ?? 0,
      meditation: int.tryParse('${json['meditation'] ?? 0}') ?? 0,
      breathing: int.tryParse('${json['breathing'] ?? 0}') ?? 0,
    );
  }
}

class YogaUpcomingSessionSummary {
  final String bookingId;
  final String sessionId;
  final String title;
  final String instructorName;
  final String level;
  final int durationMinutes;
  final String dateLabel;
  final String timeLabel;
  final String thumbnailUrl;
  final bool isBooked;
  final String status;

  const YogaUpcomingSessionSummary({
    required this.bookingId,
    required this.sessionId,
    required this.title,
    required this.instructorName,
    required this.level,
    required this.durationMinutes,
    required this.dateLabel,
    required this.timeLabel,
    this.thumbnailUrl = '',
    this.isBooked = true,
    this.status = 'CONFIRMED',
  });

  String get durationLabel => '$durationMinutes min';

  static String _titleCase(String raw, {String fallback = 'Beginner'}) {
    final v = raw.trim();
    if (v.isEmpty) return fallback;
    return '${v[0].toUpperCase()}${v.substring(1).toLowerCase()}';
  }

  factory YogaUpcomingSessionSummary.fromJson(Map<String, dynamic> json) {
    final startRaw = (json['scheduled_start_at'] ?? '').toString();
    final startDt = DateTime.tryParse(startRaw)?.toLocal();
    return YogaUpcomingSessionSummary(
      bookingId: (json['booking_id'] ?? '').toString(),
      sessionId: (json['session_id'] ?? json['id'] ?? '').toString(),
      title: (json['title'] ?? 'Yoga session').toString().trim(),
      instructorName: (json['instructor_name'] ?? 'Instructor').toString().trim(),
      level: _titleCase((json['level'] ?? '').toString()),
      durationMinutes: int.tryParse('${json['duration_minutes'] ?? 30}') ?? 30,
      dateLabel: startDt != null
          ? DateFormat('EEE, d MMM yyyy').format(startDt)
          : '-',
      timeLabel: startDt != null
          ? '${DateFormat('h:mm a').format(startDt)} IST'
          : '-',
      thumbnailUrl: (json['thumbnail_url'] ?? '').toString().trim(),
      isBooked: json['is_booked'] == true,
      status: (json['status'] ?? 'CONFIRMED').toString().trim(),
    );
  }

  YogaBookingItem toBookingItem({required String participantName}) {
    return YogaBookingItem(
      apiId: bookingId,
      bookingId: bookingId,
      yogaClass: YogaLiveClassItem(
        id: sessionId,
        title: title,
        instructor: instructorName,
        dateLabel: dateLabel,
        timeLabel: timeLabel,
        durationLabel: durationLabel,
        level: level,
        feeInr: 0,
        description: '',
        isBooked: isBooked,
      ),
      sessionType: 'Group class',
      participant: participantName.isNotEmpty ? participantName : 'Myself',
      status: YogaBookingStatus.upcoming,
    );
  }
}

class YogaRecommendedItem {
  final String id;
  final String title;
  final String category;
  final String yogaType;
  final String level;
  final int durationSeconds;
  final String thumbnailUrl;
  final bool hasAccess;

  const YogaRecommendedItem({
    required this.id,
    required this.title,
    required this.category,
    required this.yogaType,
    required this.level,
    required this.durationSeconds,
    this.thumbnailUrl = '',
    this.hasAccess = true,
  });

  int get durationMinutes =>
      durationSeconds > 0 ? (durationSeconds / 60).round().clamp(1, 180) : 15;

  String get subtitle {
    final tag = yogaType.isNotEmpty ? yogaType : level;
    return '$durationMinutes min • $tag';
  }

  static String _titleCase(String raw, {String fallback = 'Beginner'}) {
    final v = raw.trim();
    if (v.isEmpty) return fallback;
    return '${v[0].toUpperCase()}${v.substring(1).toLowerCase()}';
  }

  factory YogaRecommendedItem.fromJson(Map<String, dynamic> json) {
    return YogaRecommendedItem(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? 'Practice').toString().trim(),
      category: (json['category'] ?? 'YOGA').toString().trim().toUpperCase(),
      yogaType: (json['yoga_type'] ?? '').toString().trim(),
      level: _titleCase((json['level'] ?? '').toString()),
      durationSeconds:
          int.tryParse('${json['duration_seconds'] ?? 900}') ?? 900,
      thumbnailUrl: (json['thumbnail_url'] ?? '').toString().trim(),
      hasAccess: json['has_access'] != false,
    );
  }
}

class YogaWellnessJourneySummary {
  final int enrollmentId;
  final int programmeId;
  final String title;
  final int currentDay;
  final int totalDays;

  const YogaWellnessJourneySummary({
    this.enrollmentId = 0,
    this.programmeId = 0,
    this.title = '',
    this.currentDay = 1,
    this.totalDays = 7,
  });

  double get progress =>
      totalDays > 0 ? (currentDay / totalDays).clamp(0.0, 1.0) : 0.0;

  factory YogaWellnessJourneySummary.fromJson(Map<String, dynamic> json) {
    return YogaWellnessJourneySummary(
      enrollmentId: int.tryParse('${json['enrollment_id'] ?? 0}') ?? 0,
      programmeId: int.tryParse('${json['programme_id'] ?? 0}') ?? 0,
      title: (json['title'] ?? 'Wellness Journey').toString().trim(),
      currentDay: int.tryParse('${json['current_day'] ?? 1}') ?? 1,
      totalDays: int.tryParse('${json['total_days'] ?? 7}') ?? 7,
    );
  }
}
