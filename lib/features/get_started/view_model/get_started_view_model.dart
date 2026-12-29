import 'dart:async';

import 'package:flutter/material.dart';
import 'package:zemyora/features/login/view/login_screen.dart';
import 'package:zemyora/providers/view_model.dart';

class GetStartedSlide {
  final String badgeLabel;
  final String imageAsset;
  final String title;
  final String subtitle;

  const GetStartedSlide({
    required this.badgeLabel,
    required this.imageAsset,
    required this.title,
    required this.subtitle,
  });
}

/// ViewModel for Get Started View Model in the Get Started feature.
class GetStartedViewModel extends ViewModel {
  final PageController pageController = PageController();
  Timer? _autoSlideTimer;
  int _currentIndex = 0;

  GetStartedViewModel() {
    _startAutoSlide();
  }

  int get currentIndex => _currentIndex;

  final List<GetStartedSlide> slides = const [
    GetStartedSlide(
      badgeLabel: 'Holistic care',
      imageAsset: 'assets/images/get_started_hero.jpg',
      title: 'Care for every\npart of you.',
      subtitle:
          'Ayurveda doctors, mindful movement\nand personal wellness — in one place.',
    ),
    GetStartedSlide(
      badgeLabel: 'Guided rituals',
      imageAsset: 'assets/images/get_started_hero.jpg',
      title: 'Rooted in ancient\nAyurveda wisdom.',
      subtitle:
          'Personalized routines, herbal guidance\nand daily check-ins tailored to your dosha.',
    ),
    GetStartedSlide(
      badgeLabel: 'Mindful living',
      imageAsset: 'assets/images/get_started_hero.jpg',
      title: 'Calm your mind,\nrestore your body.',
      subtitle:
          'Book consultations, track progress\nand nurture lasting balance every day.',
    ),
  ];

  void _startAutoSlide() {
    _autoSlideTimer?.cancel();
    _autoSlideTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!pageController.hasClients) return;
      final nextIndex = (_currentIndex + 1) % slides.length;
      pageController.animateToPage(
        nextIndex,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  /// Handles user action: on page changed.
  void onPageChanged(int index) {
    if (_currentIndex == index) return;
    _currentIndex = index;
    notifyListeners();
  }

  /// Handles user action: on get started.
  void onGetStarted(BuildContext context) {
    Navigator.pushNamed(context, LoginScreen.routeName);
  }

  /// Handles user action: on sign in.
  void onSignIn(BuildContext context) {
    Navigator.pushNamed(context, LoginScreen.routeName);
  }

  @override
  void dispose() {
    _autoSlideTimer?.cancel();
    pageController.dispose();
    super.dispose();
  }
}
