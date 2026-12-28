import 'package:intl/intl.dart';
import 'package:zemyora/features/my_appointments/model/appointment_item_model.dart';
import 'package:zemyora/features/my_appointments/model/treatment_plan_model.dart';
import 'package:zemyora/features/my_appointments/repo/my_appointments_repo.dart';
import 'package:zemyora/providers/view_model.dart';
import 'package:zemyora/utils/api_helper.dart';

export 'package:zemyora/features/my_appointments/model/treatment_plan_model.dart';

class TreatmentPlanViewModel extends ViewModel {
  final MyAppointmentsRepo _repo = MyAppointmentsRepo();
  final AppointmentItem? appointment;

  bool _isLoading = false;
  String? _errorMessage;
  String _doctorName = '';
  String _doctorSubtitle = '';
  String _doctorImageUrl = '';
  String _patientName = '';
  String _issuedDateLabel = '';
  String _badgeLabel = '';
  String _planDurationLabel = '';
  String _followUpDateLabel = '';
  List<DietMealItem> _dietPlan = [];
  List<String> _dailyRoutines = [];
  String _footerNote = '';

  TreatmentPlanViewModel({this.appointment}) {
    if (appointment != null) {
      _doctorName = appointment!.doctor.name;
      _doctorSubtitle =
          '${appointment!.doctor.qualification} · ${appointment!.doctor.specialisation}';
      _doctorImageUrl = appointment!.doctor.imageUrl;
      _patientName = appointment!.patientName;
      final clean = appointment!.longDateLabel.replaceFirst(
        RegExp(r'^[A-Za-z]+,\s*'),
        '',
      );
      if (clean.isNotEmpty) {
        _issuedDateLabel = 'Plan issued · $clean';
      }
    }
    loadTreatmentPlan();
  }

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get doctorName => _doctorName;
  String get doctorSubtitle => _doctorSubtitle;
  String get doctorImageUrl => _doctorImageUrl;
  String get patientName => _patientName;
  String get issuedDateLabel => _issuedDateLabel;
  String get badgeLabel => _badgeLabel;
  String get planDurationLabel => _planDurationLabel;
  String get followUpDateLabel => _followUpDateLabel;
  List<DietMealItem> get dietPlan => List.unmodifiable(_dietPlan);
  List<String> get dailyRoutines => List.unmodifiable(_dailyRoutines);
  String get footerNote => _footerNote;

  Future<void> loadTreatmentPlan() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      Map<String, dynamic> data = {};
      final planId = appointment?.treatmentPlanId;
      if (planId != null && planId.isNotEmpty) {
        data = await _repo.getTreatmentPlanDetail(planId);
      } else {
        final list = await _repo.getTreatmentPlans();
        if (list.isNotEmpty) {
          if (appointment != null) {
            final match = list.where(
              (e) => (e['appointment_id'] ?? e['appointment'])?.toString() ==
                  appointment!.id,
            );
            data = match.isNotEmpty ? match.first : list.first;
          } else {
            data = list.first;
          }
        }
      }

      if (data.isNotEmpty) {
        _applyData(data);
      }
    } catch (e) {
      _errorMessage = ApiHelper.extractError(
        e,
        fallback: 'Unable to load treatment plan.',
      );
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _applyData(Map<String, dynamic> data) {
    if (data['doctor_name'] != null) {
      _doctorName = data['doctor_name'].toString();
    }
    if (data['doctor'] is Map) {
      final d = data['doctor'] as Map;
      _doctorName = (d['full_name'] ?? d['name'] ?? _doctorName).toString();
      final qual = (d['qualification'] ?? 'BAMS').toString();
      final spec = (d['specialisation'] ?? d['specialization'] ?? '').toString();
      if (spec.isNotEmpty) _doctorSubtitle = '$qual · $spec';
      _doctorImageUrl =
          (d['avatar_url'] ?? d['image_url'] ?? _doctorImageUrl).toString();
    }
    if (data['patient_name'] != null) {
      _patientName = data['patient_name'].toString();
    }

    final issuedRaw = (data['issued_at'] ?? data['created_at'] ?? '').toString();
    final issuedDt = DateTime.tryParse(issuedRaw)?.toLocal();
    if (issuedDt != null) {
      _issuedDateLabel =
          'Plan issued · ${DateFormat('d MMM yyyy').format(issuedDt)}';
    }

    final statusRaw = (data['status'] ?? data['badge'] ?? '').toString();
    if (statusRaw.isNotEmpty) {
      _badgeLabel =
          '${statusRaw[0].toUpperCase()}${statusRaw.substring(1).toLowerCase()}';
    }

    final durationDays = data['duration_days'] ?? data['duration'];
    final startRaw = data['start_date']?.toString() ?? '';
    final endRaw = data['end_date']?.toString() ?? '';
    if (data['duration_label'] != null) {
      _planDurationLabel = data['duration_label'].toString();
    } else if (durationDays != null) {
      final startDt = DateTime.tryParse(startRaw);
      final endDt = DateTime.tryParse(endRaw);
      if (startDt != null && endDt != null) {
        _planDurationLabel =
            '$durationDays days · ${DateFormat('d MMM').format(startDt)}–${DateFormat('d MMM').format(endDt)}';
      } else {
        _planDurationLabel = '$durationDays days';
      }
    }

    final followRaw =
        (data['follow_up_date'] ?? data['next_review_date'] ?? '').toString();
    final followDt = DateTime.tryParse(followRaw)?.toLocal();
    _followUpDateLabel = followDt != null
        ? DateFormat('d MMM yyyy').format(followDt)
        : followRaw;

    final mealsRaw = data['diet_plan'] ?? data['meals'] ?? data['diet_meals'];
    if (mealsRaw is List) {
      _dietPlan = mealsRaw
          .whereType<Map>()
          .map((m) => DietMealItem.fromJson(Map<String, dynamic>.from(m)))
          .toList();
    }

    final routineRaw =
        data['daily_routine'] ?? data['wellness_routine'] ?? data['routines'];
    if (routineRaw is List) {
      _dailyRoutines = routineRaw
          .map((e) {
            if (e is Map) {
              return (e['title'] ?? e['name'] ?? '').toString();
            }
            return e.toString();
          })
          .where((s) => s.trim().isNotEmpty)
          .toList();
    }

    _footerNote = (data['notes'] ?? data['disclaimer'] ?? '').toString();
  }
}
