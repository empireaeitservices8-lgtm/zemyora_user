import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:zemyora/features/my_appointments/model/appointment_item_model.dart';
import 'package:zemyora/features/my_appointments/model/time_slot_model.dart';
import 'package:zemyora/features/my_appointments/repo/my_appointments_repo.dart';
import 'package:zemyora/features/my_appointments/view/reschedule_success_screen.dart';
import 'package:zemyora/features/my_appointments/view_model/reschedule_success_view_model.dart';
import 'package:zemyora/providers/view_model.dart';
import 'package:zemyora/utils/api_helper.dart';

/// ViewModel for Reschedule Appointment View Model in the My Appointments & Care Plans feature.
/// Uses APIs: GET /api/v1/doctors/{id}/slots/, POST /api/v1/appointments/{id}/reschedule/.
class RescheduleAppointmentViewModel extends ViewModel {
  final MyAppointmentsRepo _repo = MyAppointmentsRepo();
  final AppointmentItem appointment;

  late DateTime _selectedDate;
  late DateTime _stripAnchorDate;
  List<TimeSlotOption> _timeSlots = [];
  TimeSlotOption? _selectedSlotOption;
  bool _isLoadingSlots = false;
  bool _isSubmitting = false;

  RescheduleAppointmentViewModel({required this.appointment}) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    _selectedDate = tomorrow;
    _stripAnchorDate = tomorrow;
    loadSlotsForSelectedDate();
  }

  DateTime get today {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  DateTime get selectedDate => _selectedDate;
  List<TimeSlotOption> get timeSlots => List.unmodifiable(_timeSlots);
  String get selectedSlot => _selectedSlotOption?.label ?? '';
  bool get isLoadingSlots => _isLoadingSlots;
  bool get isSubmitting => _isSubmitting;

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

  /// Handles loadSlotsForSelectedDate by calling GET /api/v1/doctors/{id}/slots/.
  Future<void> loadSlotsForSelectedDate() async {
    _isLoadingSlots = true;
    notifyListeners();
    try {
      final dateStr = DateFormat('yyyy-MM-dd').format(_selectedDate);
      _timeSlots = await _repo.getDoctorSlots(
        doctorId: appointment.doctor.id,
        date: dateStr,
      );
      final firstAvailable = _timeSlots.where((s) => s.isAvailable);
      _selectedSlotOption =
          firstAvailable.isNotEmpty ? firstAvailable.first : null;
    } catch (_) {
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
    notifyListeners();
    loadSlotsForSelectedDate();
  }

  /// Handles selectSlot by calling POST /api/v1/appointments/{id}/reschedule/.
  void selectSlot(TimeSlotOption option) {
    if (!option.isAvailable || _selectedSlotOption?.label == option.label) {
      return;
    }
    _selectedSlotOption = option;
    notifyListeners();
  }

  /// Handles onConfirmReschedule by calling POST /api/v1/appointments/{id}/reschedule/.
  Future<void> onConfirmReschedule(BuildContext context) async {
    if (_isSubmitting) return;
    final slot = _selectedSlotOption;
    if (slot == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(duration: const Duration(seconds: 1), 
          content: Text('Please select an available time slot.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    _isSubmitting = true;
    notifyListeners();
    try {
      final newStartAtUtc = slot.startAtUtc.isNotEmpty
          ? slot.startAtUtc
          : _buildFallbackUtc(slot.label);
      await _repo.rescheduleAppointment(
        appointmentId: appointment.id,
        newStartAtUtc: newStartAtUtc,
      );
      if (!context.mounted) return;
      final previousDateTime = appointment.dateTimeLabel;
      Navigator.pushNamedAndRemoveUntil(
        context,
        RescheduleSuccessScreen.routeName,
        (route) => false,
        arguments: RescheduleSuccessParams(
          appointment: appointment,
          newDateLabel: newShortDateLabel,
          newTimeLabel: '${slot.label} IST',
          previousDateTimeLabel: previousDateTime,
        ),
      );
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(duration: const Duration(seconds: 1), 
            content: Text(
              ApiHelper.extractError(
                e,
                fallback: 'Unable to reschedule appointment.',
              ),
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  String _buildFallbackUtc(String slotLabel) {
    try {
      final parsedTime = DateFormat('hh:mm a').parse(slotLabel.trim());
      final localDt = DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        parsedTime.hour,
        parsedTime.minute,
      );
      return localDt.toUtc().toIso8601String();
    } catch (_) {
      return _selectedDate.toUtc().toIso8601String();
    }
  }
}
