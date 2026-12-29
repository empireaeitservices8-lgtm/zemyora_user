import 'package:flutter/material.dart';
import 'package:zemyora/features/get_started/view/get_started_screen.dart';
import 'package:zemyora/providers/view_model.dart';

/// ViewModel for Onboarding View Model in the Onboarding feature.
class OnboardingViewModel extends ViewModel {
  int _currentStep = 0;

  int get currentStep => _currentStep;
  int get totalSteps => 2;

  /// Handles user action: on continue.
  void onContinue(BuildContext context) {
    _currentStep = 1;
    notifyListeners();
    Navigator.pushNamed(context, GetStartedScreen.routeName);
  }
}
