import 'package:flutter/material.dart';
import 'package:zemyora/features/doc/view_model/doc_view_model.dart';
import 'package:zemyora/features/my_appointments/view/book_appointment_screen.dart';
import 'package:zemyora/features/my_appointments/view/cancel_appointment_screen.dart';
import 'package:zemyora/features/my_appointments/view/reschedule_appointment_screen.dart';
import 'package:zemyora/features/my_appointments/view_model/book_appointment_view_model.dart';
import 'package:zemyora/providers/view_model.dart';

enum AppointmentStatus { upcoming, completed, cancelled }

class AppointmentItem {
  final String id;
  final DoctorModel doctor;
  final String consultationType;
  final String patientName;
  final String dateTimeLabel;
  final String longDateLabel;
  final String timeOnlyLabel;
  final String? cancelledOn;
  final String refundStatus;
  AppointmentStatus status;

  AppointmentItem({
    required this.id,
    required this.doctor,
    required this.consultationType,
    required this.patientName,
    required this.dateTimeLabel,
    required this.longDateLabel,
    required this.timeOnlyLabel,
    required this.status,
    this.cancelledOn,
    this.refundStatus = 'Refunded',
  });
}

class MyAppointmentsViewModel extends ViewModel {
  AppointmentStatus _selectedTab;

  MyAppointmentsViewModel({
    AppointmentStatus initialTab = AppointmentStatus.upcoming,
  }) : _selectedTab = initialTab;

  static const _drMeera = DoctorModel(
    id: 'doc_1',
    name: 'Dr. Meera Nair',
    specialisation: 'Ayurveda physician',
    availability: 'Tomorrow',
    experienceYears: 12,
    consultationFee: 600,
    languages: ['English', 'Malayalam', 'Hindi'],
    imageAsset: 'assets/images/doc_meera.jpg',
    profileImageAsset: 'assets/images/doc_meera_cutout.png',
  );

  final List<AppointmentItem> _appointments = [
    AppointmentItem(
      id: 'ZM-261223',
      doctor: _drMeera,
      consultationType: 'Video consultation',
      patientName: 'Anaya Menon',
      dateTimeLabel: 'Wed, 23 Dec · 10:30 AM IST',
      longDateLabel: 'Wednesday, 23 December 2026',
      timeOnlyLabel: '10:30 AM IST',
      status: AppointmentStatus.upcoming,
    ),
    AppointmentItem(
      id: 'ZM-261210',
      doctor: _drMeera,
      consultationType: 'Video consultation',
      patientName: 'Anaya Menon',
      dateTimeLabel: 'Thu, 10 Dec · 11:30 AM IST',
      longDateLabel: 'Thursday, 10 December 2026',
      timeOnlyLabel: '11:30 AM IST',
      status: AppointmentStatus.completed,
    ),
    AppointmentItem(
      id: 'ZM-261217',
      doctor: _drMeera,
      consultationType: 'Video consultation',
      patientName: 'Anaya Menon',
      dateTimeLabel: 'Thu, 17 Dec · 10:30 AM IST',
      longDateLabel: 'Thursday, 17 December 2026',
      timeOnlyLabel: '10:30 AM IST',
      cancelledOn: '16 Dec 2026',
      refundStatus: 'Refunded',
      status: AppointmentStatus.cancelled,
    ),
  ];

  AppointmentStatus get selectedTab => _selectedTab;

  List<AppointmentItem> get filteredAppointments =>
      _appointments.where((a) => a.status == _selectedTab).toList();

  String get sectionTitle {
    switch (_selectedTab) {
      case AppointmentStatus.upcoming:
        return 'Upcoming appointment';
      case AppointmentStatus.completed:
        return 'Completed appointments';
      case AppointmentStatus.cancelled:
        return 'Cancelled appointments';
    }
  }

  void setTab(AppointmentStatus tab) {
    if (_selectedTab == tab) return;
    _selectedTab = tab;
    notifyListeners();
  }

  void cancelAppointment(AppointmentItem item) {
    item.status = AppointmentStatus.cancelled;
    notifyListeners();
  }

  void onReschedule(BuildContext context, AppointmentItem item) {
    Navigator.pushNamed(
      context,
      RescheduleAppointmentScreen.routeName,
      arguments: item,
    );
  }

  void onBookAgain(BuildContext context, AppointmentItem item) {
    Navigator.pushNamed(
      context,
      BookAppointmentScreen.routeName,
      arguments: BookAppointmentParams(doctor: item.doctor),
    );
  }

  Future<void> onOpenCancel(BuildContext context, AppointmentItem item) async {
    final cancelled = await Navigator.pushNamed(
      context,
      CancelAppointmentScreen.routeName,
      arguments: item,
    );
    if (cancelled == true) {
      _selectedTab = AppointmentStatus.cancelled;
      notifyListeners();
    }
  }
}
