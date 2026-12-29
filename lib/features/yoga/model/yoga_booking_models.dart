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
  final String bookingId;
  final YogaLiveClassItem yogaClass;
  final String sessionType;
  final String participant;
  final YogaBookingStatus status;
  final bool isReadyToJoin;
  final bool hasRecording;

  const YogaBookingItem({
    required this.bookingId,
    required this.yogaClass,
    required this.sessionType,
    required this.participant,
    required this.status,
    this.isReadyToJoin = false,
    this.hasRecording = false,
  });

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

  const YogaRecordedClassItem({
    required this.id,
    required this.title,
    required this.instructor,
    required this.durationLabel,
    required this.level,
    required this.progress,
    required this.description,
  });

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
