/// Response model for GET /api/v1/yoga/live-sessions/{id}/booking-options/.
class YogaBookingOptionsResponse {
  final int sessionId;
  final String title;
  final int instructorId;
  final String instructorName;
  final int durationMinutes;
  final int priceInr;
  final String formattedPrice;
  final String selectedSessionFormat;
  final String selectedDate;
  final String timezone;
  final List<YogaSessionTypeOption> sessionTypes;
  final List<YogaDateOption> dates;
  final List<YogaTimeSlotOption> availableTimes;
  final List<YogaParticipantOption> participants;

  const YogaBookingOptionsResponse({
    this.sessionId = 0,
    this.title = '',
    this.instructorId = 0,
    this.instructorName = '',
    this.durationMinutes = 30,
    this.priceInr = 0,
    this.formattedPrice = '₹0',
    this.selectedSessionFormat = 'GROUP',
    this.selectedDate = '',
    this.timezone = 'Asia/Kolkata',
    this.sessionTypes = const [],
    this.dates = const [],
    this.availableTimes = const [],
    this.participants = const [],
  });

  factory YogaBookingOptionsResponse.fromJson(Map<String, dynamic> json) {
    final priceDouble =
        double.tryParse('${json['display_price'] ?? json['price_inr'] ?? 0}') ??
            0;
    final rawTypes = json['session_types'];
    final rawDates = json['dates'];
    final rawTimes = json['available_times'];
    final rawParticipants = json['participants'];

    return YogaBookingOptionsResponse(
      sessionId: int.tryParse('${json['session_id'] ?? 0}') ?? 0,
      title: (json['title'] ?? '').toString().trim(),
      instructorId: int.tryParse('${json['instructor_id'] ?? 0}') ?? 0,
      instructorName: (json['instructor_name'] ?? '').toString().trim(),
      durationMinutes:
          int.tryParse('${json['duration_minutes'] ?? 30}') ?? 30,
      priceInr: priceDouble.round(),
      formattedPrice:
          (json['formatted_price'] ?? '₹${priceDouble.round()}').toString(),
      selectedSessionFormat:
          (json['selected_session_format'] ?? 'GROUP').toString().toUpperCase(),
      selectedDate: (json['selected_date'] ?? '').toString().trim(),
      timezone: (json['timezone'] ?? 'Asia/Kolkata').toString().trim(),
      sessionTypes: rawTypes is List
          ? rawTypes
              .whereType<Map>()
              .map((e) =>
                  YogaSessionTypeOption.fromJson(Map<String, dynamic>.from(e)))
              .toList()
          : const [],
      dates: rawDates is List
          ? rawDates
              .whereType<Map>()
              .map((e) => YogaDateOption.fromJson(Map<String, dynamic>.from(e)))
              .toList()
          : const [],
      availableTimes: rawTimes is List
          ? rawTimes
              .whereType<Map>()
              .map((e) =>
                  YogaTimeSlotOption.fromJson(Map<String, dynamic>.from(e)))
              .toList()
          : const [],
      participants: rawParticipants is List
          ? rawParticipants
              .whereType<Map>()
              .map((e) =>
                  YogaParticipantOption.fromJson(Map<String, dynamic>.from(e)))
              .toList()
          : const [],
    );
  }
}

/// Session type option (GROUP / INDIVIDUAL) returned by booking-options API.
class YogaSessionTypeOption {
  final String value;
  final String label;
  final String subtitle;
  final bool isSelected;

  const YogaSessionTypeOption({
    required this.value,
    required this.label,
    required this.subtitle,
    this.isSelected = false,
  });

  factory YogaSessionTypeOption.fromJson(Map<String, dynamic> json) {
    return YogaSessionTypeOption(
      value: (json['value'] ?? 'GROUP').toString().toUpperCase(),
      label: (json['label'] ?? 'Group class').toString().trim(),
      subtitle: (json['subtitle'] ?? '').toString().trim(),
      isSelected: json['is_selected'] == true,
    );
  }
}

/// Date chip option returned by booking-options API.
class YogaDateOption {
  final String date;
  final String day;
  final String weekday;
  final String monthLabel;
  final bool hasSlots;
  final bool isSelected;

  const YogaDateOption({
    required this.date,
    required this.day,
    required this.weekday,
    required this.monthLabel,
    this.hasSlots = false,
    this.isSelected = false,
  });

  factory YogaDateOption.fromJson(Map<String, dynamic> json) {
    return YogaDateOption(
      date: (json['date'] ?? '').toString().trim(),
      day: (json['day'] ?? '').toString().trim(),
      weekday: (json['weekday'] ?? '').toString().trim(),
      monthLabel: (json['month_label'] ?? '').toString().trim(),
      hasSlots: json['has_slots'] == true,
      isSelected: json['is_selected'] == true,
    );
  }
}

/// Available time slot option returned by booking-options API.
class YogaTimeSlotOption {
  final int sessionId;
  final String title;
  final String scheduledStartAt;
  final String date;
  final String timeLabel;
  final String timezone;
  final int durationMinutes;
  final int spotsRemaining;
  final int priceInr;
  final String formattedPrice;
  final bool isAvailable;
  final bool isSelected;

  const YogaTimeSlotOption({
    required this.sessionId,
    required this.title,
    required this.scheduledStartAt,
    required this.date,
    required this.timeLabel,
    this.timezone = 'Asia/Kolkata',
    this.durationMinutes = 30,
    this.spotsRemaining = 0,
    this.priceInr = 0,
    this.formattedPrice = '₹0',
    this.isAvailable = true,
    this.isSelected = false,
  });

  factory YogaTimeSlotOption.fromJson(Map<String, dynamic> json) {
    final priceDouble =
        double.tryParse('${json['display_price'] ?? json['price_inr'] ?? 0}') ??
            0;
    return YogaTimeSlotOption(
      sessionId: int.tryParse('${json['session_id'] ?? 0}') ?? 0,
      title: (json['title'] ?? '').toString().trim(),
      scheduledStartAt: (json['scheduled_start_at'] ?? '').toString().trim(),
      date: (json['date'] ?? '').toString().trim(),
      timeLabel: (json['time_label'] ?? '').toString().trim(),
      timezone: (json['timezone'] ?? 'Asia/Kolkata').toString().trim(),
      durationMinutes:
          int.tryParse('${json['duration_minutes'] ?? 30}') ?? 30,
      spotsRemaining: int.tryParse('${json['spots_remaining'] ?? 0}') ?? 0,
      priceInr: priceDouble.round(),
      formattedPrice:
          (json['formatted_price'] ?? '₹${priceDouble.round()}').toString(),
      isAvailable: json['is_available'] != false,
      isSelected: json['is_selected'] == true,
    );
  }
}

/// Participant option returned by booking-options API.
class YogaParticipantOption {
  final int patientProfileId;
  final String fullName;
  final String relationship;
  final String relationshipLabel;
  final bool isOwner;

  const YogaParticipantOption({
    required this.patientProfileId,
    required this.fullName,
    this.relationship = 'SELF',
    this.relationshipLabel = 'Myself',
    this.isOwner = false,
  });

  String get initials {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'Z';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  factory YogaParticipantOption.fromJson(Map<String, dynamic> json) {
    return YogaParticipantOption(
      patientProfileId:
          int.tryParse('${json['patient_profile_id'] ?? 0}') ?? 0,
      fullName: (json['full_name'] ?? 'Myself').toString().trim(),
      relationship: (json['relationship'] ?? 'SELF').toString().trim(),
      relationshipLabel:
          (json['relationship_label'] ?? 'Myself').toString().trim(),
      isOwner: json['is_owner'] == true,
    );
  }
}
