import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:zemyora/features/my_appointments/view/reschedule_success_screen.dart';
import 'package:zemyora/features/my_appointments/view_model/book_appointment_view_model.dart';
import 'package:zemyora/features/my_appointments/view_model/my_appointments_view_model.dart';
import 'package:zemyora/features/my_appointments/view_model/reschedule_success_view_model.dart';
import 'package:zemyora/providers/view_model.dart';

class RescheduleAppointmentViewModel extends ViewModel {
  final AppointmentItem appointment;

  static const List<TimeSlotOption> timeSlots = [
    TimeSlotOption('09:00 AM'),
    TimeSlotOption('10:30 AM'),
    TimeSlotOption('11:30 AM'),
    TimeSlotOption('02:00 PM'),
    TimeSlotOption('03:30 PM', isAvailable: false),
    TimeSlotOption('04:30 PM'),
  ];

  late DateTime _selectedDate;
  late DateTime _stripAnchorDate;
  String _selectedSlot = '11:30 AM';

  RescheduleAppointmentViewModel({required this.appointment}) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    _selectedDate = tomorrow;
    _stripAnchorDate = tomorrow;
  }

  DateTime get today {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  DateTime get selectedDate => _selectedDate;
  String get selectedSlot => _selectedSlot;

  List<DateTime> get visibleDates {
    final start = _stripAnchorDate.subtract(const Duration(days: 1));
    return List.generate(5, (i) => start.add(Duration(days: i)));
  }

  bool isPastDate(DateTime date) => date.isBefore(today);

  bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  String get monthYearLabel => DateFormat('MMM yyyy').format(_selectedDate);

  String get newLongDateLabel =>
      DateFormat('EEE, d MMMM yyyy').format(_selectedDate);

  String get newShortDateLabel =>
      DateFormat('EEE, d MMM yyyy').format(_selectedDate);

  void selectDate(DateTime date, {bool recenterStrip = false}) {
    final normalized = DateTime(date.year, date.month, date.day);
    if (isPastDate(normalized)) return;
    _selectedDate = normalized;
    if (recenterStrip) {
      _stripAnchorDate = normalized;
    }
    notifyListeners();
  }

  void selectSlot(TimeSlotOption option) {
    if (!option.isAvailable || _selectedSlot == option.label) return;
    _selectedSlot = option.label;
    notifyListeners();
  }

  void onConfirmReschedule(BuildContext context) {
    final previousDateTime = appointment.dateTimeLabel;
    Navigator.pushNamedAndRemoveUntil(
      context,
      RescheduleSuccessScreen.routeName,
      (route) => false,
      arguments: RescheduleSuccessParams(
        appointment: appointment,
        newDateLabel: newShortDateLabel,
        newTimeLabel: '$_selectedSlot IST',
        previousDateTimeLabel: previousDateTime,
      ),
    );
  }
}
