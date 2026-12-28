import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:zemyora/features/doc/model/doctor_model.dart';
import 'package:zemyora/features/doc/repo/doc_repo.dart';
import 'package:zemyora/features/my_appointments/model/time_slot_model.dart';
import 'package:zemyora/features/my_appointments/view/book_appointment_screen.dart';
import 'package:zemyora/features/my_appointments/view_model/book_appointment_view_model.dart';
import 'package:zemyora/providers/view_model.dart';

export 'package:zemyora/features/doc/model/doctor_model.dart';

class DoctorProfileViewModel extends ViewModel {
  final DocRepo _repo = DocRepo();
  DoctorModel _doctor;

  DateTime _selectedDate = DateTime.now();
  List<TimeSlotOption> _slots = [];
  TimeSlotOption? _selectedSlotOption;
  ConsultationType _consultationType = ConsultationType.video;
  bool _isLoadingSlots = true;

  DoctorProfileViewModel({required DoctorModel doctor}) : _doctor = doctor {
    _loadDoctorAndSlots();
  }

  DoctorModel get doctor => _doctor;
  DateTime get selectedDate => _selectedDate;
  List<TimeSlotOption> get slots => _slots;
  bool get isLoadingSlots => _isLoadingSlots;
  String get selectedSlot => _selectedSlotOption?.label ?? '';
  String? get selectedSlotUtc => _selectedSlotOption?.startAtUtc;
  ConsultationType get consultationType => _consultationType;

  String get formattedDate => DateFormat('EEE, d MMM').format(_selectedDate);

  Future<void> _loadDoctorAndSlots() async {
    await Future.wait([
      _fetchDoctorDetail(),
      fetchSlotsForDate(_selectedDate),
    ]);
  }

  Future<void> _fetchDoctorDetail() async {
    if (_doctor.id.isEmpty) return;
    try {
      final detail = await _repo.getDoctorDetail(_doctor.id);
      if (detail != null) {
        _doctor = detail;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('DoctorProfileViewModel._fetchDoctorDetail error: $e');
    }
  }

  Future<void> fetchSlotsForDate(DateTime date) async {
    _isLoadingSlots = true;
    notifyListeners();
    try {
      final isoDate = DateFormat('yyyy-MM-dd').format(date);
      _slots = await _repo.getDoctorSlots(
        doctorId: _doctor.id,
        date: isoDate,
      );
      final firstAvailable = _slots.where((s) => s.isAvailable);
      _selectedSlotOption =
          firstAvailable.isNotEmpty ? firstAvailable.first : null;
    } catch (e) {
      debugPrint('DoctorProfileViewModel.fetchSlotsForDate error: $e');
      _slots = [];
      _selectedSlotOption = null;
    } finally {
      _isLoadingSlots = false;
      notifyListeners();
    }
  }

  void selectDate(DateTime date) {
    _selectedDate = date;
    fetchSlotsForDate(date);
  }

  void selectSlotOption(TimeSlotOption option) {
    if (!option.isAvailable) return;
    _selectedSlotOption = option;
    notifyListeners();
  }

  void selectConsultationType(ConsultationType type) {
    if (_consultationType == type) return;
    _consultationType = type;
    notifyListeners();
  }

  void onBookAppointment(BuildContext context) {
    Navigator.pushNamed(
      context,
      BookAppointmentScreen.routeName,
      arguments: BookAppointmentParams(
        doctor: _doctor,
        initialDate: _selectedDate,
        initialSlot: _selectedSlotOption?.label,
        initialSlotUtc: _selectedSlotOption?.startAtUtc,
        initialConsultationType: _consultationType,
      ),
    );
  }
}
