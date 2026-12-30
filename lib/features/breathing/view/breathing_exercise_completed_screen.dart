import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/breathing/model/breathing_model.dart';
import 'package:zemyora/features/breathing/view/breathing_exercises_screen.dart';
import 'package:zemyora/features/breathing/view/guided_breathing_screen.dart';
import 'package:zemyora/helpers/sp_helper.dart';
import 'package:zemyora/utils/sp_keys.dart' as sp_keys;
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';

/// UI screen for Breathing Exercise Completed Screen in the Breathing Exercises feature.
/// Celebrates a completed breathing session with staggered premium animations.
class BreathingExerciseCompletedScreen extends StatefulWidget {
  static const String routeName = '/breathing-exercise-completed';

  final BreathingExerciseItem exercise;

  const BreathingExerciseCompletedScreen({
    super.key,
    required this.exercise,
  });

  @override
  State<BreathingExerciseCompletedScreen> createState() =>
      _BreathingExerciseCompletedScreenState();
}

class _BreathingExerciseCompletedScreenState
    extends State<BreathingExerciseCompletedScreen>
    with TickerProviderStateMixin {
  late final AnimationController _entranceController;
  late final AnimationController _ambientController;

  late final Animation<double> _badgeScale;
  late final Animation<double> _checkProgress;
  late final Animation<double> _burstProgress;
  late final Animation<double> _titleFade;
  late final Animation<Offset> _titleSlide;
  late final Animation<double> _cardFade;
  late final Animation<Offset> _cardSlide;
  late final Animation<double> _buttonFade;
  late final Animation<Offset> _buttonSlide;

  String _firstName = '';

  @override
  void initState() {
    super.initState();
    HapticFeedback.mediumImpact();
    _loadUserName();

    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1450),
    );

    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3400),
    )..repeat();

    _badgeScale = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.0, 0.42, curve: Curves.easeOutBack),
    );

    _checkProgress = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.24, 0.56, curve: Curves.easeOutCubic),
    );

    _burstProgress = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.12, 0.74, curve: Curves.easeOutQuart),
    );

    _titleFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.36, 0.66, curve: Curves.easeOut),
    );
    _titleSlide = Tween<Offset>(
      begin: const Offset(0, 0.24),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.36, 0.66, curve: Curves.easeOutCubic),
      ),
    );

    _cardFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.50, 0.84, curve: Curves.easeOut),
    );
    _cardSlide = Tween<Offset>(
      begin: const Offset(0, 0.18),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.50, 0.84, curve: Curves.easeOutCubic),
      ),
    );

    _buttonFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.68, 1.0, curve: Curves.easeOut),
    );
    _buttonSlide = Tween<Offset>(
      begin: const Offset(0, 0.22),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.68, 1.0, curve: Curves.easeOutCubic),
      ),
    );

    _entranceController.forward();
  }

  /// Loads the logged-in user's first name from local storage for a personalised greeting.
  Future<void> _loadUserName() async {
    final full = await SpHelper.getString(sp_keys.keyUserName);
    if (!mounted || full == null || full.trim().isEmpty) return;
    final first = full.trim().split(RegExp(r'\s+')).first;
    setState(() => _firstName = first);
  }

  @override
  void dispose() {
    _entranceController.dispose();
    _ambientController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    final exercise = widget.exercise;
    final headline =
        _firstName.isNotEmpty ? 'Well done, $_firstName!' : 'Well done!';

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: ZemyoraBackground(
          child: SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                20.w,
                30.spMin,
                20.w,
                bottomInset > 0 ? 12.h : 20.h,
              ),
              child: Column(
                children: [
                  // Top bar
                  SizedBox(
                    height: 42.h,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Material(
                            color: Colors.white.withValues(alpha: 0.94),
                            shape: const CircleBorder(),
                            child: InkWell(
                              onTap: () => Navigator.maybePop(context),
                              customBorder: const CircleBorder(),
                              child: SizedBox(
                                width: 40.w,
                                height: 40.w,
                                child: Icon(
                                  Icons.arrow_back_rounded,
                                  size: 20.sp,
                                  color: ZemyoraColors.headingDark,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Text(
                          'Exercise completed',
                          style: TextStyle(
                            fontSize: 17.sp,
                            fontWeight: FontWeight.w700,
                            color: ZemyoraColors.headingDark,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const Spacer(flex: 2),

                  // Animated Celebration Hero Badge + Calm Breathing Halo + Sparkles
                  SizedBox(
                    width: 196.w,
                    height: 196.w,
                    child: AnimatedBuilder(
                      animation: Listenable.merge([
                        _entranceController,
                        _ambientController,
                      ]),
                      builder: (context, _) {
                        final pulse =
                            math.sin(_ambientController.value * math.pi * 2);
                        final breatheScale = 1.0 + (pulse * 0.045);
                        final ringOpacity = (0.30 - (pulse * 0.10))
                            .clamp(0.08, 0.38);

                        return Stack(
                          alignment: Alignment.center,
                          children: [
                            // Outer calm breathing aura
                            Transform.scale(
                              scale: breatheScale *
                                  (0.85 + 0.15 * _badgeScale.value),
                              child: Container(
                                width: 164.w,
                                height: 164.w,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: RadialGradient(
                                    colors: [
                                      ZemyoraColors.forestGreen
                                          .withValues(alpha: 0.0),
                                      ZemyoraColors.sageRing
                                          .withValues(alpha: ringOpacity),
                                    ],
                                  ),
                                ),
                              ),
                            ),

                            // Celebratory radial botanical particles
                            CustomPaint(
                              size: Size(196.w, 196.w),
                              painter: _BreathingSparklePainter(
                                progress: _burstProgress.value,
                                ambientPhase: _ambientController.value,
                              ),
                            ),

                            // Concentric sage + cream badge with animated checkmark
                            ScaleTransition(
                              scale: _badgeScale,
                              child: Container(
                                width: 124.w,
                                height: 124.w,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: ZemyoraColors.sageRing
                                      .withValues(alpha: 0.78),
                                  boxShadow: [
                                    BoxShadow(
                                      color: ZemyoraColors.forestGreen
                                          .withValues(alpha: 0.14),
                                      blurRadius: 24,
                                      offset: const Offset(0, 10),
                                    ),
                                  ],
                                ),
                                alignment: Alignment.center,
                                child: Container(
                                  width: 90.w,
                                  height: 90.w,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: const Color(0xFFFAF9F4),
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 2,
                                    ),
                                  ),
                                  alignment: Alignment.center,
                                  child: CustomPaint(
                                    size: Size(40.w, 40.w),
                                    painter: _BreathingCheckPainter(
                                      progress: _checkProgress.value,
                                      color: ZemyoraColors.forestGreen,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  SizedBox(height: 8.h),

                  // Staggered Title & Subtitle
                  FadeTransition(
                    opacity: _titleFade,
                    child: SlideTransition(
                      position: _titleSlide,
                      child: Column(
                        children: [
                          Text(
                            headline,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 23.sp,
                              fontWeight: FontWeight.w800,
                              color: ZemyoraColors.headingDark,
                              letterSpacing: -0.4,
                            ),
                          ),
                          SizedBox(height: 6.h),
                          Text(
                            'You completed your breathing practice.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12.5.sp,
                              color: ZemyoraColors.mutedText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 24.h),

                  // Staggered Frosted Practice Summary Card with Shimmer Sweep
                  FadeTransition(
                    opacity: _cardFade,
                    child: SlideTransition(
                      position: _cardSlide,
                      child: AnimatedBuilder(
                        animation: _ambientController,
                        builder: (context, child) {
                          return ClipRRect(
                            borderRadius: BorderRadius.circular(22.r),
                            child: Stack(
                              children: [
                                child!,
                                Positioned.fill(
                                  child: IgnorePointer(
                                    child: CustomPaint(
                                      painter: _BreathingShimmerPainter(
                                        progress: _ambientController.value,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                        child: Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(20.w),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFAF9F4)
                                .withValues(alpha: 0.92),
                            borderRadius: BorderRadius.circular(22.r),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.95),
                              width: 1.2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: ZemyoraColors.forestGreen
                                    .withValues(alpha: 0.08),
                                blurRadius: 22,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Practice summary',
                                    style: TextStyle(
                                      fontSize: 13.5.sp,
                                      fontWeight: FontWeight.w700,
                                      color: ZemyoraColors.headingDark,
                                    ),
                                  ),
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 10.w,
                                      vertical: 4.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFDFEAD4),
                                      borderRadius: BorderRadius.circular(12.r),
                                    ),
                                    child: Text(
                                      'Completed',
                                      style: TextStyle(
                                        fontSize: 10.5.sp,
                                        fontWeight: FontWeight.w700,
                                        color: ZemyoraColors.forestGreen,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 12.h),
                              Row(
                                children: [
                                  Container(
                                    width: 44.w,
                                    height: 44.w,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFE4ECD8),
                                      borderRadius: BorderRadius.circular(14.r),
                                    ),
                                    alignment: Alignment.center,
                                    child: Icon(
                                      Icons.air_rounded,
                                      color: ZemyoraColors.forestGreen,
                                      size: 22.sp,
                                    ),
                                  ),
                                  SizedBox(width: 12.w),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          exercise.title,
                                          style: TextStyle(
                                            fontSize: 15.sp,
                                            fontWeight: FontWeight.w800,
                                            color: ZemyoraColors.headingDark,
                                          ),
                                        ),
                                        SizedBox(height: 2.h),
                                        Text(
                                          'Self-guided session',
                                          style: TextStyle(
                                            fontSize: 12.sp,
                                            color: ZemyoraColors.mutedText,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              Padding(
                                padding: EdgeInsets.symmetric(vertical: 14.h),
                                child: Divider(
                                  color: ZemyoraColors.inactiveDot
                                      .withValues(alpha: 0.55),
                                  height: 1,
                                ),
                              ),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Time practised',
                                    style: TextStyle(
                                      fontSize: 12.sp,
                                      color: ZemyoraColors.mutedText,
                                    ),
                                  ),
                                  Text(
                                    exercise.durationLabel,
                                    style: TextStyle(
                                      fontSize: 13.sp,
                                      fontWeight: FontWeight.w700,
                                      color: ZemyoraColors.headingDark,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  const Spacer(flex: 3),

                  // Staggered CTA buttons
                  FadeTransition(
                    opacity: _buttonFade,
                    child: SlideTransition(
                      position: _buttonSlide,
                      child: Column(
                        children: [
                          Container(
                            width: double.infinity,
                            height: 54.h,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(28.r),
                              boxShadow: [
                                BoxShadow(
                                  color: ZemyoraColors.forestGreen
                                      .withValues(alpha: 0.24),
                                  blurRadius: 18,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: Material(
                              color: ZemyoraColors.forestGreen,
                              borderRadius: BorderRadius.circular(28.r),
                              child: InkWell(
                                onTap: () {
                                  Navigator.of(context).pushNamedAndRemoveUntil(
                                    BreathingExercisesScreen.routeName,
                                    (route) => route.isFirst,
                                  );
                                },
                                borderRadius: BorderRadius.circular(28.r),
                                child: Padding(
                                  padding:
                                      EdgeInsets.symmetric(horizontal: 24.w),
                                  child: Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      Text(
                                        'Explore exercises',
                                        style: TextStyle(
                                          fontSize: 14.5.sp,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white,
                                        ),
                                      ),
                                      Align(
                                        alignment: Alignment.centerRight,
                                        child: Icon(
                                          Icons.arrow_forward_rounded,
                                          color: Colors.white,
                                          size: 20.sp,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: 12.h),
                          SizedBox(
                            width: double.infinity,
                            height: 50.h,
                            child: OutlinedButton(
                              onPressed: () {
                                Navigator.of(context).pushReplacementNamed(
                                  GuidedBreathingScreen.routeName,
                                  arguments: exercise,
                                );
                              },
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(
                                  color: ZemyoraColors.forestGreen
                                      .withValues(alpha: 0.55),
                                  width: 1.1,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(26.r),
                                ),
                              ),
                              child: Text(
                                'Practice again',
                                style: TextStyle(
                                  fontSize: 13.5.sp,
                                  fontWeight: FontWeight.w700,
                                  color: ZemyoraColors.headingDark,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Custom animated checkmark stroke painter.
class _BreathingCheckPainter extends CustomPainter {
  final double progress;
  final Color color;

  _BreathingCheckPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;

    final paint = Paint()
      ..color = color
      ..strokeWidth = 3.6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final p1 = Offset(size.width * 0.22, size.height * 0.53);
    final p2 = Offset(size.width * 0.42, size.height * 0.72);
    final p3 = Offset(size.width * 0.80, size.height * 0.30);

    final path = Path()..moveTo(p1.dx, p1.dy);
    if (progress < 0.45) {
      final t = progress / 0.45;
      path.lineTo(
        p1.dx + (p2.dx - p1.dx) * t,
        p1.dy + (p2.dy - p1.dy) * t,
      );
    } else {
      path.lineTo(p2.dx, p2.dy);
      final t = ((progress - 0.45) / 0.55).clamp(0.0, 1.0);
      path.lineTo(
        p2.dx + (p3.dx - p2.dx) * t,
        p2.dy + (p3.dy - p2.dy) * t,
      );
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _BreathingCheckPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

/// Celebratory radial botanical sparkle particles around the badge.
class _BreathingSparklePainter extends CustomPainter {
  final double progress;
  final double ambientPhase;

  _BreathingSparklePainter({
    required this.progress,
    required this.ambientPhase,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    final center = Offset(size.width / 2, size.height / 2);
    final colors = [
      ZemyoraColors.forestGreen,
      const Color(0xFF7FA37C),
      const Color(0xFFD2A95E),
      const Color(0xFFA8C69F),
    ];

    const count = 12;
    for (int i = 0; i < count; i++) {
      final angle = (i * (2 * math.pi / count)) + (ambientPhase * 0.25);
      final maxRadius = (size.width * 0.44) + ((i % 3) * 6.0);
      final radius =
          (size.width * 0.27) + (maxRadius - size.width * 0.27) * progress;
      final fade = (1.0 - (progress * 0.55)).clamp(0.0, 1.0);
      final twinkle = 0.65 + 0.35 * math.sin((ambientPhase * 2 * math.pi) + i);

      final pos = Offset(
        center.dx + math.cos(angle) * radius,
        center.dy + math.sin(angle) * radius,
      );

      final paint = Paint()
        ..color =
            colors[i % colors.length].withValues(alpha: fade * twinkle * 0.85)
        ..style = PaintingStyle.fill;

      final dotRadius = (i % 2 == 0) ? 3.4 : 2.2;
      canvas.drawCircle(pos, dotRadius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _BreathingSparklePainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.ambientPhase != ambientPhase;
}

/// Subtle diagonal ambient shimmer sweep across the frosted summary card.
class _BreathingShimmerPainter extends CustomPainter {
  final double progress;

  _BreathingShimmerPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final sweepX = -size.width * 0.6 + (size.width * 2.2 * progress);
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withValues(alpha: 0.0),
          Colors.white.withValues(alpha: 0.32),
          Colors.white.withValues(alpha: 0.0),
        ],
      ).createShader(
        Rect.fromLTWH(sweepX, 0, size.width * 0.45, size.height),
      );
    canvas.drawRect(Offset.zero & size, paint);
  }

  @override
  bool shouldRepaint(covariant _BreathingShimmerPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
