import 'package:flutter/material.dart';
import 'package:zemyora/features/my_appointments/model/appointment_item_model.dart';
import 'package:zemyora/features/my_appointments/repo/my_appointments_repo.dart';
import 'package:zemyora/features/my_appointments/view/book_appointment_screen.dart';
import 'package:zemyora/features/my_appointments/view/cancel_appointment_screen.dart';
import 'package:zemyora/features/my_appointments/view/reschedule_appointment_screen.dart';
import 'package:zemyora/features/my_appointments/view_model/book_appointment_view_model.dart';
import 'package:zemyora/providers/view_model.dart';
import 'package:zemyora/utils/api_helper.dart';

export 'package:zemyora/features/my_appointments/model/appointment_item_model.dart';

/// ViewModel for My Appointments View Model in the My Appointments & Care Plans feature.
/// Uses APIs: GET /api/v1/appointments/.
class MyAppointmentsViewModel extends ViewModel {
  final MyAppointmentsRepo _repo = MyAppointmentsRepo();
  AppointmentStatus _selectedTab;
  bool _isLoading = false;
  String? _errorMessage;

  final Map<AppointmentStatus, List<AppointmentItem>> _byTab = {
    AppointmentStatus.upcoming: [],
    AppointmentStatus.completed: [],
    AppointmentStatus.cancelled: [],
  };

  MyAppointmentsViewModel({
    AppointmentStatus initialTab = AppointmentStatus.upcoming,
  }) : _selectedTab = initialTab {
    loadAppointments();
  }

  AppointmentStatus get selectedTab => _selectedTab;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<AppointmentItem> get filteredAppointments =>
      List.unmodifiable(_byTab[_selectedTab] ?? const []);

  String get sectionTitle {
    switch (_selectedTab) {
      case AppointmentStatus.upcoming:
        return 'Upcoming appointments';
      case AppointmentStatus.completed:
        return 'Completed appointments';
      case AppointmentStatus.cancelled:
        return 'Cancelled appointments';
    }
  }

  /// Handles loadAppointments by calling GET /api/v1/appointments/.
  Future<void> loadAppointments({AppointmentStatus? tab}) async {
    final target = tab ?? _selectedTab;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _byTab[target] = await _repo.getAppointments(statusGroup: target);
    } catch (e) {
      _errorMessage = ApiHelper.extractError(
        e,
        fallback: 'Unable to load appointments.',
      );
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setTab(AppointmentStatus tab) {
    if (_selectedTab == tab) return;
    _selectedTab = tab;
    loadAppointments(tab: tab);
  }

  /// Handles user action: on reschedule.
  void onReschedule(BuildContext context, AppointmentItem item) {
    Navigator.pushNamed(
      context,
      RescheduleAppointmentScreen.routeName,
      arguments: item,
    );
  }

  /// Handles user action: on book again.
  void onBookAgain(BuildContext context, AppointmentItem item) {
    Navigator.pushNamed(
      context,
      BookAppointmentScreen.routeName,
      arguments: BookAppointmentParams(doctor: item.doctor),
    );
  }

  /// Handles user action: on open cancel.
  Future<void> onOpenCancel(BuildContext context, AppointmentItem item) async {
    final cancelled = await Navigator.pushNamed(
      context,
      CancelAppointmentScreen.routeName,
      arguments: item,
    );
    if (cancelled == true) {
      _selectedTab = AppointmentStatus.cancelled;
      await loadAppointments(tab: AppointmentStatus.cancelled);
    }
  }
}
