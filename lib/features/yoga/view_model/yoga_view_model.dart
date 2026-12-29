import 'package:zemyora/features/yoga/model/yoga_session_model.dart';
import 'package:zemyora/providers/view_model.dart';

export 'package:zemyora/features/yoga/model/yoga_session_model.dart';

/// ViewModel for Yoga View Model in the Yoga feature.
class YogaViewModel extends ViewModel {
  static const List<String> categories = [
    'All',
    'Morning Flow',
    'Pranayama',
    'Sleep & Calm',
    'Dosha Balance',
  ];

  String _selectedCategory = 'All';
  bool _onlySaved = false;

  final List<YogaSessionItem> _sessions = [
    YogaSessionItem(
      id: 'yoga-live-1',
      title: 'Sunrise Surya Namaskar & Breath',
      instructor: 'Acharya Ananya',
      category: 'Morning Flow',
      durationLabel: '30 min',
      level: 'All levels',
      doshaTag: 'Vata • Kapha',
      isLive: true,
      scheduleLabel: 'Live • Starts in 15 min',
      description:
          'A gentle, grounding sun salutation sequence paired with Nadi Shodhana pranayama to awaken joints and steady energy.',
    ),
    YogaSessionItem(
      id: 'yoga-2',
      title: 'Nadi Shodhana & Cooling Breath',
      instructor: 'Dr. Kavya Menon',
      category: 'Pranayama',
      durationLabel: '15 min',
      level: 'Beginner',
      doshaTag: 'Pitta Balance',
      description:
          'Alternate nostril breathing and Sheetali pranayama to calm mental heat, lower stress, and restore clarity.',
    ),
    YogaSessionItem(
      id: 'yoga-3',
      title: 'Restorative Yoga Nidra',
      instructor: 'Meera Nair',
      category: 'Sleep & Calm',
      durationLabel: '25 min',
      level: 'All levels',
      doshaTag: 'Vata Calm',
      description:
          'Guided body-scan relaxation to release deep muscular tension and prepare the nervous system for restful sleep.',
    ),
    YogaSessionItem(
      id: 'yoga-4',
      title: 'Agni Boost Core & Twist Flow',
      instructor: 'Rohan Varma',
      category: 'Dosha Balance',
      durationLabel: '35 min',
      level: 'Intermediate',
      doshaTag: 'Kapha Energise',
      description:
          'Warming spinal twists and standing postures designed to stimulate digestive fire (Agni) and lift sluggishness.',
    ),
    YogaSessionItem(
      id: 'yoga-5',
      title: 'Gentle Neck, Shoulder & Spine Reset',
      instructor: 'Acharya Ananya',
      category: 'Morning Flow',
      durationLabel: '18 min',
      level: 'Beginner',
      doshaTag: 'All Doshas',
      description:
          'Mindful desk-recovery mobility sequence easing stiffness across the upper back, neck, and lower spine.',
    ),
  ];

  String get selectedCategory => _selectedCategory;
  bool get onlySaved => _onlySaved;

  YogaSessionItem get featuredLiveSession =>
      _sessions.firstWhere((s) => s.isLive, orElse: () => _sessions.first);

  List<YogaSessionItem> get filteredSessions {
    return _sessions.where((session) {
      final matchesCategory =
          _selectedCategory == 'All' || session.category == _selectedCategory;
      final matchesSaved = !_onlySaved || session.isSaved;
      return matchesCategory && matchesSaved;
    }).toList();
  }

  /// Updates user selection (select category).
  void selectCategory(String category) {
    if (_selectedCategory == category) return;
    _selectedCategory = category;
    notifyListeners();
  }

  /// Toggles UI/feature state (toggle only saved).
  void toggleOnlySaved() {
    _onlySaved = !_onlySaved;
    notifyListeners();
  }

  /// Toggles UI/feature state (toggle saved).
  void toggleSaved(String id) {
    final index = _sessions.indexWhere((s) => s.id == id);
    if (index == -1) return;
    _sessions[index].isSaved = !_sessions[index].isSaved;
    notifyListeners();
  }
}
