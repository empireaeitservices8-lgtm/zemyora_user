import 'package:zemyora/features/wellness/model/wellness_model.dart';
import 'package:zemyora/providers/view_model.dart';

export 'package:zemyora/features/wellness/model/wellness_model.dart';

/// ViewModel for Wellness View Model in the Wellness & Prakriti feature.
class WellnessViewModel extends ViewModel {
  String _primaryDosha = 'Vata–Pitta';
  String _prakritiSummary =
      'Creative and focused constitution. Warm, grounding meals and steady sleep rhythms keep you balanced.';

  final List<AyurvedaRitualItem> _rituals = [
    AyurvedaRitualItem(
      id: 'r1',
      title: 'Warm water with soaked raisins',
      timeOfDay: 'Morning • 7:00 AM',
      benefit: 'Supports gentle digestion & hydration',
      isCompleted: true,
    ),
    AyurvedaRitualItem(
      id: 'r2',
      title: 'Abhyanga (warm sesame oil massage)',
      timeOfDay: 'Morning • 7:30 AM',
      benefit: 'Calms Vata & nourishes skin',
    ),
    AyurvedaRitualItem(
      id: 'r3',
      title: 'Mindful midday lunch (largest meal)',
      timeOfDay: 'Afternoon • 1:00 PM',
      benefit: 'Aligns with peak digestive Agni',
    ),
    AyurvedaRitualItem(
      id: 'r4',
      title: 'Triphala or chamomile wind-down',
      timeOfDay: 'Night • 9:30 PM',
      benefit: 'Promotes restorative sleep',
    ),
  ];

  final List<WellnessPlanItem> _plans = const [
    WellnessPlanItem(
      id: 'p1',
      title: '14-Day Gut & Agni Reset',
      duration: '2 weeks',
      focus: 'Digestion & Energy',
      summary:
          'Personalised spice infusions, meal timing, and gentle post-meal walks.',
    ),
    WellnessPlanItem(
      id: 'p2',
      title: 'Deep Sleep & Nervous System Calm',
      duration: '21 days',
      focus: 'Stress & Sleep',
      summary:
          'Evening oil rituals, guided Yoga Nidra, and screen-free wind-down cues.',
    ),
    WellnessPlanItem(
      id: 'p3',
      title: 'Seasonal Ritucharya Immunity',
      duration: '30 days',
      focus: 'Immunity',
      summary:
          'Seasonal herbal support and breathwork tailored to your Prakriti.',
    ),
  ];

  String get primaryDosha => _primaryDosha;
  String get prakritiSummary => _prakritiSummary;
  List<AyurvedaRitualItem> get rituals => List.unmodifiable(_rituals);
  List<WellnessPlanItem> get plans => _plans;

  int get completedRitualsCount =>
      _rituals.where((item) => item.isCompleted).length;

  double get ritualProgress =>
      _rituals.isEmpty ? 0 : completedRitualsCount / _rituals.length;

  /// Toggles UI/feature state (toggle ritual).
  void toggleRitual(String id) {
    final index = _rituals.indexWhere((r) => r.id == id);
    if (index == -1) return;
    _rituals[index].isCompleted = !_rituals[index].isCompleted;
    notifyListeners();
  }

  /// Saves updated data (update prakriti).
  void updatePrakriti(String dosha) {
    _primaryDosha = dosha;
    switch (dosha) {
      case 'Vata':
        _prakritiSummary =
            'Air & Ether dominant. Favour warm, cooked foods, oil massage, and consistent daily routines.';
        break;
      case 'Pitta':
        _prakritiSummary =
            'Fire & Water dominant. Favour cooling herbs, moderate exercise, and calm evening wind-downs.';
        break;
      case 'Kapha':
        _prakritiSummary =
            'Earth & Water dominant. Favour light, spiced meals, brisk morning movement, and invigorating breathwork.';
        break;
      default:
        _prakritiSummary =
            'Creative and focused constitution. Warm, grounding meals and steady sleep rhythms keep you balanced.';
    }
    notifyListeners();
  }
}
