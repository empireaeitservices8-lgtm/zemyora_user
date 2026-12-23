import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:zemyora/features/doc/view/select_patient_screen.dart';
import 'package:zemyora/features/doc/view_model/doc_view_model.dart';
import 'package:zemyora/features/doc/view_model/doctor_profile_view_model.dart';
import 'package:zemyora/features/doc/view_model/select_patient_view_model.dart';
import 'package:zemyora/providers/view_model.dart';

class BookAppointmentParams {
  final DoctorModel doctor;
  final DateTime? initialDate;
  final String? initialSlot;
  final ConsultationType? initialConsultationType;

  const BookAppointmentParams({
    required this.doctor,
    this.initialDate,
    this.initialSlot,
    this.initialConsultationType,
  });
}

class TimeSlotOption {
  final String label;
  final bool isAvailable;

  const TimeSlotOption(this.label, {this.isAvailable = true});
}

class BookAppointmentViewModel extends ViewModel {
  final DoctorModel doctor;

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
  late String _selectedSlot;
  late ConsultationType _consultationType;

  BookAppointmentViewModel({required BookAppointmentParams params})
      : doctor = params.doctor {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final initial = params.initialDate != null
        ? DateTime(
            params.initialDate!.year,
            params.initialDate!.month,
            params.initialDate!.day,
          )
        : today;
    _selectedDate = initial.isBefore(today) ? today : initial;
    _stripAnchorDate = _selectedDate;
    _selectedSlot = params.initialSlot ?? '10:30 AM';
    _consultationType =
        params.initialConsultationType ?? ConsultationType.video;
  }

  DateTime get today {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  DateTime get selectedDate => _selectedDate;
  String get selectedSlot => _selectedSlot;
  ConsultationType get consultationType => _consultationType;

  /// Returns 5 consecutive dates with yesterday (or anchor-1) first,
  /// matching the 5-pill date strip in the design.
  List<DateTime> get visibleDates {
    final start = _stripAnchorDate.subtract(const Duration(days: 1));
    return List.generate(5, (i) => start.add(Duration(days: i)));
  }

  bool isPastDate(DateTime date) => date.isBefore(today);

  bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  String get monthYearLabel => DateFormat('MMM yyyy').format(_selectedDate);

  String get summaryLabel =>
      '${DateFormat('d MMM yyyy').format(_selectedDate)} · $_selectedSlot IST';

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

  void selectConsultationType(ConsultationType type) {
    if (_consultationType == type) return;
    _consultationType = type;
    notifyListeners();
  }

  void onContinue(BuildContext context) {
    Navigator.pushNamed(
      context,
      SelectPatientScreen.routeName,
      arguments: SelectPatientParams(
        doctor: doctor,
        selectedDate: _selectedDate,
        selectedSlot: _selectedSlot,
        consultationType: _consultationType,
      ),
    );
  }
}
