import 'package:intl/intl.dart';

class TimeSlotOption {
  final String label;
  final String startAtUtc;
  final bool isAvailable;

  const TimeSlotOption(
    this.label, {
    this.startAtUtc = '',
    this.isAvailable = true,
  });

  factory TimeSlotOption.fromJson(Map<String, dynamic> json) {
    final startUtc = (json['start_at_utc'] ??
            json['start_at'] ??
            json['start_time_utc'] ??
            json['slot_start'] ??
            '')
        .toString();
    String label = (json['display_time'] ??
            json['label'] ??
            json['start_time_local'] ??
            '')
        .toString()
        .trim();
    if (label.isEmpty && startUtc.isNotEmpty) {
      final parsed = DateTime.tryParse(startUtc)?.toLocal();
      if (parsed != null) {
        label = DateFormat('hh:mm a').format(parsed);
      }
    }
    if (label.isEmpty) {
      label = (json['time'] ?? '').toString();
    }
    final available = json['is_available'] != false &&
        json['available'] != false &&
        json['status']?.toString().toUpperCase() != 'BOOKED';
    return TimeSlotOption(
      label.isEmpty ? 'Slot' : label,
      startAtUtc: startUtc,
      isAvailable: available,
    );
  }
}
