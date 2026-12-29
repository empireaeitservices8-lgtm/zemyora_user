import 'package:zemyora/providers/view_model.dart';

/// ViewModel for Main Page View Model in the Main Navigation Shell feature.
class MainPageViewModel extends ViewModel {
  int _currentIndex = 0;

  int get currentIndex => _currentIndex;

  void setTab(int index) {
    if (_currentIndex == index) return;
    _currentIndex = index;
    notifyListeners();
  }
}
