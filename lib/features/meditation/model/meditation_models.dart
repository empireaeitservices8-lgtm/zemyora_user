class MeditationLiveSessionItem {
  final String id;
  final String title;
  final String instructor;
  final String dateLabel;
  final String timeLabel;
  final String durationLabel;
  final String level;
  final int feeInr;
  final String description;

  const MeditationLiveSessionItem({
    required this.id,
    required this.title,
    required this.instructor,
    required this.dateLabel,
    required this.timeLabel,
    required this.durationLabel,
    required this.level,
    required this.feeInr,
    required this.description,
  });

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
  final String bookingId;
  final MeditationLiveSessionItem session;
  final String sessionType;
  final String participant;
  final MeditationBookingStatus status;

  const MeditationBookingItem({
    required this.bookingId,
    required this.session,
    required this.sessionType,
    required this.participant,
    required this.status,
  });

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

  const MeditationRecordedItem({
    required this.id,
    required this.title,
    required this.instructor,
    required this.durationLabel,
    required this.category,
    required this.progress,
    required this.description,
  });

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
