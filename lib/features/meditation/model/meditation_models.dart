import 'package:intl/intl.dart';
import 'package:zemyora/features/yoga/model/yoga_video_stream_model.dart';

class MeditationLiveSessionItem {
  final String id;
  final String bookingId;
  final String title;
  final String instructor;
  final String dateLabel;
  final String timeLabel;
  final String durationLabel;
  final String level;
  final int feeInr;
  final String description;
  final String thumbnailUrl;
  final bool isBooked;
  final String status;

  const MeditationLiveSessionItem({
    required this.id,
    this.bookingId = '',
    required this.title,
    required this.instructor,
    required this.dateLabel,
    required this.timeLabel,
    required this.durationLabel,
    required this.level,
    required this.feeInr,
    required this.description,
    this.thumbnailUrl = '',
    this.isBooked = false,
    this.status = '',
  });

  static String _titleCase(String raw, {String fallback = 'Beginner'}) {
    final v = raw.trim();
    if (v.isEmpty) return fallback;
    return '${v[0].toUpperCase()}${v.substring(1).toLowerCase()}';
  }

  factory MeditationLiveSessionItem.fromJson(Map<String, dynamic> json) {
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

    return MeditationLiveSessionItem(
      id: (json['session_id'] ?? json['id'] ?? '').toString(),
      bookingId: (json['booking_id'] ?? '').toString(),
      title: (json['title'] ?? 'Meditation session').toString().trim(),
      instructor: (json['instructor_name'] ?? 'Instructor').toString().trim(),
      dateLabel: dateLabel,
      timeLabel: timeLabel,
      durationLabel: durMin > 0 ? '$durMin min' : '20 min',
      level: _titleCase((json['level'] ?? '').toString()),
      feeInr: priceDouble.round(),
      description: (json['description'] ?? '').toString().trim(),
      thumbnailUrl: (json['thumbnail_url'] ?? '').toString().trim(),
      isBooked: json['is_booked'] == true,
      status: (json['status'] ?? '').toString().trim(),
    );
  }

  static const List<MeditationLiveSessionItem> defaults = [
    MeditationLiveSessionItem(
      id: 'morning_mindfulness',
      title: 'Morning Mindfulness',
      instructor: 'Anjali Menon',
      dateLabel: 'Fri, 25 Dec 2026',
      timeLabel: '7:30 AM IST',
      durationLabel: '20 min',
      level: 'Beginner',
      feeInr: 149,
      description:
          'A guided practice focused on present-moment awareness, suitable for beginners.',
    ),
    MeditationLiveSessionItem(
      id: 'evening_relaxation',
      title: 'Evening Relaxation',
      instructor: 'Anjali Menon',
      dateLabel: 'Fri, 25 Dec 2026',
      timeLabel: '8:00 PM IST',
      durationLabel: '25 min',
      level: 'Beginner',
      feeInr: 149,
      description:
          'Unwind from the day with body-scan awareness and calm breath anchors.',
    ),
    MeditationLiveSessionItem(
      id: 'sunday_meditation',
      title: 'Sunday Meditation',
      instructor: 'Anjali Menon',
      dateLabel: 'Sun, 27 Dec 2026',
      timeLabel: '9:00 AM IST',
      durationLabel: '30 min',
      level: 'Intermediate',
      feeInr: 199,
      description:
          'Deepen stillness and clarity with guided silent intervals.',
    ),
  ];
}

enum MeditationBookingStatus { upcoming, completed, cancelled }

class MeditationBookingItem {
  final String apiId;
  final String bookingId;
  final MeditationLiveSessionItem session;
  final String sessionType;
  final String participant;
  final int? patientProfileId;
  final MeditationBookingStatus status;
  final int amountPaidInr;
  final String formattedAmountPaid;
  final String paymentStatusLabel;
  final YogaJoinRoomModel? agoraSession;
  final int? sessionLengthMinutes;
  final int? attendanceMinutes;

  const MeditationBookingItem({
    this.apiId = '',
    required this.bookingId,
    required this.session,
    required this.sessionType,
    required this.participant,
    this.patientProfileId,
    required this.status,
    this.amountPaidInr = 0,
    this.formattedAmountPaid = '',
    this.paymentStatusLabel = 'Paid',
    this.agoraSession,
    this.sessionLengthMinutes,
    this.attendanceMinutes,
  });

  static MeditationBookingStatus _parseStatus(
    String bookingStatus,
    String sessionStatus,
  ) {
    final b = bookingStatus.trim().toUpperCase();
    final s = sessionStatus.trim().toUpperCase();
    if (b == 'CANCELLED' || b == 'CANCELED' || b == 'REFUNDED') {
      return MeditationBookingStatus.cancelled;
    }
    if (b == 'COMPLETED' || b == 'ATTENDED' || s == 'COMPLETED') {
      return MeditationBookingStatus.completed;
    }
    return MeditationBookingStatus.upcoming;
  }

  factory MeditationBookingItem.fromJson(Map<String, dynamic> json) {
    final sessionRaw = json['session'];
    final sessionMap = sessionRaw is Map
        ? Map<String, dynamic>.from(sessionRaw)
        : <String, dynamic>{};
    final bookingStatus = (json['status'] ?? 'CONFIRMED').toString();
    final sessionStatus = (sessionMap['status'] ?? 'SCHEDULED').toString();
    final formatRaw =
        (sessionMap['session_format'] ?? 'GROUP').toString().toUpperCase();
    final sessionType =
        formatRaw == 'GROUP' ? 'Group class' : 'Individual';
    final paidDouble =
        double.tryParse('${json['amount_paid_inr'] ?? 0}') ?? 0;
    final parsedSession = MeditationLiveSessionItem.fromJson(sessionMap);
    final effectiveFee =
        paidDouble > 0 ? paidDouble.round() : parsedSession.feeInr;

    return MeditationBookingItem(
      apiId: (json['id'] ?? '').toString(),
      bookingId: (json['booking_code'] ?? json['id'] ?? '').toString(),
      session: parsedSession,
      sessionType: sessionType,
      participant: (json['patient_name'] ?? 'Myself').toString().trim(),
      patientProfileId: int.tryParse('${json['patient_profile'] ?? ''}'),
      status: _parseStatus(bookingStatus, sessionStatus),
      amountPaidInr: effectiveFee,
      formattedAmountPaid: (json['formatted_amount_paid'] ??
              (effectiveFee > 0 ? '₹$effectiveFee' : ''))
          .toString()
          .trim(),
      paymentStatusLabel:
          (json['payment_status_label'] ?? 'Paid').toString().trim(),
    );
  }

  static List<MeditationBookingItem> get defaults => [
        MeditationBookingItem(
          bookingId: 'ZM-251226',
          session: MeditationLiveSessionItem.defaults[0],
          sessionType: 'Group class',
          participant: 'Anaya Menon',
          status: MeditationBookingStatus.upcoming,
        ),
        MeditationBookingItem(
          bookingId: 'ZM-201220',
          session: MeditationLiveSessionItem.defaults[0],
          sessionType: 'Group class',
          participant: 'Anaya Menon',
          status: MeditationBookingStatus.completed,
        ),
        MeditationBookingItem(
          bookingId: 'ZM-181214',
          session: MeditationLiveSessionItem.defaults[2],
          sessionType: 'Group class',
          participant: 'Anaya Menon',
          status: MeditationBookingStatus.cancelled,
        ),
      ];
}

class MeditationRecordedItem {
  final String id;
  final String title;
  final String instructor;
  final String durationLabel;
  final String category;
  final double progress;
  final String description;
  final String thumbnailUrl;
  final String videoUrl;
  final int durationSeconds;
  final int watchedSeconds;
  final bool hasAccess;

  const MeditationRecordedItem({
    required this.id,
    required this.title,
    required this.instructor,
    required this.durationLabel,
    required this.category,
    required this.progress,
    required this.description,
    this.thumbnailUrl = '',
    this.videoUrl = '',
    this.durationSeconds = 0,
    this.watchedSeconds = 0,
    this.hasAccess = true,
  });

  factory MeditationRecordedItem.fromJson(Map<String, dynamic> json) {
    final durSec = int.tryParse('${json['duration_seconds'] ?? 0}') ?? 0;
    final durMin = durSec > 0 ? (durSec / 60).round() : 10;
    final progressPct =
        double.tryParse('${json['progress_percent'] ?? 0}') ?? 0;
    final isCompleted = json['is_completed'] == true;

    return MeditationRecordedItem(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? 'Guided meditation').toString().trim(),
      instructor: (json['instructor_name'] ?? 'Instructor').toString().trim(),
      durationLabel: '$durMin min',
      category: (json['yoga_type'] ?? json['category'] ?? 'Mindfulness')
          .toString()
          .trim(),
      progress:
          isCompleted ? 1.0 : (progressPct / 100.0).clamp(0.0, 1.0),
      description: (json['description'] ?? '').toString().trim(),
      thumbnailUrl: (json['thumbnail_url'] ?? '').toString().trim(),
      videoUrl: (json['video_url'] ?? '').toString().trim(),
      durationSeconds: durSec,
      watchedSeconds: int.tryParse('${json['watched_seconds'] ?? 0}') ?? 0,
      hasAccess: json['has_access'] != false,
    );
  }

  static const List<MeditationRecordedItem> defaults = [
    MeditationRecordedItem(
      id: 'mindful_moments',
      title: 'Mindful Moments',
      instructor: 'Anjali Menon',
      durationLabel: '10 min',
      category: 'Mindfulness',
      progress: 0.4,
      description:
          'A short guided meditation for a quiet pause to reconnect and breathe at your own pace.',
    ),
    MeditationRecordedItem(
      id: 'evening_calm',
      title: 'Evening Calm',
      instructor: 'Anjali Menon',
      durationLabel: '15 min',
      category: 'Sleep',
      progress: 1.0,
      description:
          'Gentle guided relaxation to transition smoothly into sleep.',
    ),
    MeditationRecordedItem(
      id: 'morning_stillness',
      title: 'Morning Stillness',
      instructor: 'Arjun Nair',
      durationLabel: '12 min',
      category: 'Calm',
      progress: 0.0,
      description:
          'Start your morning grounded with steady breath and intention.',
    ),
    MeditationRecordedItem(
      id: 'quiet_awareness',
      title: 'Quiet Awareness',
      instructor: 'Anjali Menon',
      durationLabel: '20 min',
      category: 'Mindfulness',
      progress: 1.0,
      description:
          'Open awareness practice for clarity and emotional balance.',
    ),
  ];
}

/// Response model for GET /api/v1/yoga/meditation/home/.
class MeditationHomeResponse {
  final MeditationLiveSessionItem? nextSession;
  final List<MeditationRecordedItem> recommendedForYou;

  const MeditationHomeResponse({
    this.nextSession,
    this.recommendedForYou = const [],
  });

  factory MeditationHomeResponse.fromJson(Map<String, dynamic> json) {
    final nextRaw = json['next_session'];
    final recRaw = json['recommended_for_you'];

    return MeditationHomeResponse(
      nextSession: nextRaw is Map
          ? MeditationLiveSessionItem.fromJson(
              Map<String, dynamic>.from(nextRaw),
            )
          : null,
      recommendedForYou: recRaw is List
          ? recRaw
              .whereType<Map>()
              .map(
                (e) => MeditationRecordedItem.fromJson(
                  Map<String, dynamic>.from(e),
                ),
              )
              .toList()
          : const [],
    );
  }
}
