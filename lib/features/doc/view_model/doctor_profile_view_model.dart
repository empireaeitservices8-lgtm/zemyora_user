import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:zemyora/features/my_appointments/view/book_appointment_screen.dart';
import 'package:zemyora/features/my_appointments/view_model/book_appointment_view_model.dart';
import 'package:zemyora/features/doc/view_model/doc_view_model.dart';
import 'package:zemyora/providers/view_model.dart';

enum ConsultationType { video, audio }

class DoctorProfileViewModel extends ViewModel {
  final DoctorModel doctor;

  static const List<String> timeSlots = [
    '09:00 AM',
    '10:30 AM',
    '11:30 AM',
  ];

  DateTime _selectedDate = DateTime.now();
  String _selectedSlot = '10:30 AM';
  ConsultationType _consultationType = ConsultationType.video;

  DoctorProfileViewModel({required this.doctor});

  DateTime get selectedDate => _selectedDate;
  String get selectedSlot => _selectedSlot;
  ConsultationType get consultationType => _consultationType;

  String get formattedDate => DateFormat('EEE, d MMM').format(_selectedDate);

  void selectDate(DateTime date) {
    _selectedDate = date;
    notifyListeners();
  }

  void selectSlot(String slot) {
    if (_selectedSlot == slot) return;
    _selectedSlot = slot;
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
        doctor: doctor,
        initialDate: _selectedDate,
        initialSlot: _selectedSlot,
        initialConsultationType: _consultationType,
      ),
    );
  }
}
