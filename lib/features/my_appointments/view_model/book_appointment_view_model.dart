import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:zemyora/features/doc/model/doctor_model.dart';
import 'package:zemyora/features/doc/model/patient_profile_model.dart';
import 'package:zemyora/features/doc/view/select_patient_screen.dart';
import 'package:zemyora/features/my_appointments/model/time_slot_model.dart';
import 'package:zemyora/features/my_appointments/repo/my_appointments_repo.dart';
import 'package:zemyora/providers/view_model.dart';

export 'package:zemyora/features/my_appointments/model/time_slot_model.dart';

class BookAppointmentParams {
  final DoctorModel doctor;
  final DateTime? initialDate;
  final String? initialSlot;
  final String? initialSlotUtc;
  final ConsultationType? initialConsultationType;

  const BookAppointmentParams({
    required this.doctor,
    this.initialDate,
    this.initialSlot,
    this.initialSlotUtc,
    this.initialConsultationType,
  });
}

/// ViewModel for Book Appointment View Model in the My Appointments & Care Plans feature.
/// Uses APIs: GET /api/v1/doctors/{id}/slots/.
class BookAppointmentViewModel extends ViewModel {
  final MyAppointmentsRepo _repo = MyAppointmentsRepo();
  final DoctorModel doctor;

  late DateTime _selectedDate;
  late DateTime _stripAnchorDate;
  List<TimeSlotOption> _timeSlots = [];
  TimeSlotOption? _selectedSlotOption;
  late ConsultationType _consultationType;
  bool _isLoadingSlots = true;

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
    if (params.initialSlot != null && params.initialSlot!.isNotEmpty) {
      _selectedSlotOption = TimeSlotOption(
        params.initialSlot!,
        startAtUtc: params.initialSlotUtc ?? '',
      );
    }
    _consultationType =
        params.initialConsultationType ?? ConsultationType.video;
    fetchSlots(_selectedDate);
  }

  DateTime get today {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  DateTime get selectedDate => _selectedDate;
  List<TimeSlotOption> get timeSlots => _timeSlots;
  bool get isLoadingSlots => _isLoadingSlots;
  String get selectedSlot => _selectedSlotOption?.label ?? '';
  String get selectedSlotUtc => _selectedSlotOption?.startAtUtc ?? '';
  ConsultationType get consultationType => _consultationType;

  List<DateTime> get visibleDates {
    final start = _stripAnchorDate.subtract(const Duration(days: 1));
    return List.generate(5, (i) => start.add(Duration(days: i)));
  }

  bool isPastDate(DateTime date) => date.isBefore(today);

  bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  String get monthYearLabel => DateFormat('MMM yyyy').format(_selectedDate);

  String get summaryLabel {
    final datePart = DateFormat('d MMM yyyy').format(_selectedDate);
    if (selectedSlot.isEmpty) return datePart;
    return '$datePart · $selectedSlot IST';
  }

  /// Handles fetchSlots by calling GET /api/v1/doctors/{id}/slots/.
  Future<void> fetchSlots(DateTime date) async {
    _isLoadingSlots = true;
    notifyListeners();

    try {
      final isoDate = DateFormat('yyyy-MM-dd').format(date);
      _timeSlots = await _repo.getDoctorSlots(
        doctorId: doctor.id,
        date: isoDate,
      );
      final available = _timeSlots.where((s) => s.isAvailable).toList();
      if (_selectedSlotOption != null) {
        final match = available.where(
          (s) =>
              s.startAtUtc == _selectedSlotOption!.startAtUtc ||
              s.label == _selectedSlotOption!.label,
        );
        _selectedSlotOption = match.isNotEmpty
            ? match.first
            : (available.isNotEmpty ? available.first : null);
      } else {
        _selectedSlotOption = available.isNotEmpty ? available.first : null;
      }
    } catch (e) {
      debugPrint('BookAppointmentViewModel.fetchSlots error: $e');
      _timeSlots = [];
      _selectedSlotOption = null;
    } finally {
      _isLoadingSlots = false;
      notifyListeners();
    }
  }

  /// Updates user selection (select date).
  void selectDate(DateTime date, {bool recenterStrip = false}) {
    final normalized = DateTime(date.year, date.month, date.day);
    if (isPastDate(normalized)) return;
    _selectedDate = normalized;
    if (recenterStrip) {
      _stripAnchorDate = normalized;
    }
    _selectedSlotOption = null;
    fetchSlots(normalized);
  }

  /// Updates user selection (select slot).
  void selectSlot(TimeSlotOption option) {
    if (!option.isAvailable) return;
    _selectedSlotOption = option;
    notifyListeners();
  }

  /// Updates user selection (select consultation type).
  void selectConsultationType(ConsultationType type) {
    if (_consultationType == type) return;
    _consultationType = type;
    notifyListeners();
  }

  /// Handles user action: on continue.
  void onContinue(BuildContext context) {
    if (_selectedSlotOption == null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(duration: const Duration(seconds: 1), 
            content: Text('Please select an available time slot.'),
            backgroundColor: Color(0xFFC62828),
            behavior: SnackBarBehavior.floating,
          ),
        );
      return;
    }

    Navigator.pushNamed(
      context,
      SelectPatientScreen.routeName,
      arguments: SelectPatientParams(
        doctor: doctor,
        selectedDate: _selectedDate,
        selectedSlot: _selectedSlotOption!.label,
        selectedSlotUtc: _selectedSlotOption!.startAtUtc,
        consultationType: _consultationType,
      ),
    );
  }
}
