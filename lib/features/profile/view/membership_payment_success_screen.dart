import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/profile/model/membership_model.dart';
import 'package:zemyora/features/profile/view/my_membership_screen.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';

/// UI screen for Membership Payment Success Screen in the Profile & Account Settings feature.
class MembershipPaymentSuccessScreen extends StatefulWidget {
  static const String routeName = '/membership-payment-success';

  final String planName;
  final MembershipSubscribeResponse? subscribeResponse;

  const MembershipPaymentSuccessScreen({
    super.key,
    this.planName = 'Monthly',
    this.subscribeResponse,
  });

  @override
  State<MembershipPaymentSuccessScreen> createState() =>
      _MembershipPaymentSuccessScreenState();
}

class _MembershipPaymentSuccessScreenState
    extends State<MembershipPaymentSuccessScreen>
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

  @override
  void initState() {
    super.initState();
    HapticFeedback.mediumImpact();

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
      curve: const Interval(0.12, 0.72, curve: Curves.easeOutQuart),
    );

    _titleFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.36, 0.66, curve: Curves.easeOut),
    );
    _titleSlide = Tween<Offset>(
      begin: const Offset(0, 0.25),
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
      begin: const Offset(0, 0.28),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.68, 1.0, curve: Curves.easeOutCubic),
      ),
    );

    _entranceController.forward();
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
    final isMonthly = widget.planName == 'Monthly';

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
                          'Payment successful',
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

                  // Animated premium concentric badge + ripple + sparkle burst
                  SizedBox(
                    width: 196.w,
                    height: 196.w,
                    child: AnimatedBuilder(
                      animation: Listenable.merge([
                        _entranceController,
                        _ambientController,
                      ]),
                      builder: (context, _) {
                        final pulse = _ambientController.value;
                        final rippleScale = 1.0 + (pulse * 0.42);
                        final rippleOpacity = (1.0 - pulse).clamp(0.0, 1.0) * 0.32;
                        final breath =
                            1.0 + math.sin(pulse * 2 * math.pi) * 0.025;

                        return Stack(
                          alignment: Alignment.center,
                          children: [
                            // Expanding soft ambient ripple
                            Transform.scale(
                              scale: rippleScale,
                              child: Container(
                                width: 126.w,
                                height: 126.w,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: ZemyoraColors.forestGreen
                                        .withValues(alpha: rippleOpacity),
                                    width: 1.5,
                                  ),
                                ),
                              ),
                            ),

                            // Botanical golden-sage celebration sparkles
                            CustomPaint(
                              size: Size(196.w, 196.w),
                              painter: _CelebrationBurstPainter(
                                burst: _burstProgress.value,
                                ambient: pulse,
                              ),
                            ),

                            // Concentric badge with drawn checkmark
                            Transform.scale(
                              scale: _badgeScale.value * breath,
                              child: Container(
                                width: 132.w,
                                height: 132.w,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: ZemyoraColors.sageRing
                                      .withValues(alpha: 0.78),
                                  boxShadow: [
                                    BoxShadow(
                                      color: ZemyoraColors.forestGreen
                                          .withValues(alpha: 0.14),
                                      blurRadius: 28,
                                      spreadRadius: 2,
                                      offset: const Offset(0, 10),
                                    ),
                                  ],
                                ),
                                alignment: Alignment.center,
                                child: Container(
                                  width: 96.w,
                                  height: 96.w,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: ZemyoraColors.outerBadgeRing,
                                    border: Border.all(
                                      color: const Color(0xFFC5A869)
                                          .withValues(alpha: 0.35),
                                      width: 1.3,
                                    ),
                                  ),
                                  alignment: Alignment.center,
                                  child: CustomPaint(
                                    size: Size(42.w, 42.w),
                                    painter: _AnimatedCheckPainter(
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
                  SizedBox(height: 10.h),

                  // Staggered Title & Subtitle
                  FadeTransition(
                    opacity: _titleFade,
                    child: SlideTransition(
                      position: _titleSlide,
                      child: Column(
                        children: [
                          Text(
                            'Membership activated!',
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
                            'Your payment was successful.',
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
                  SizedBox(height: 26.h),

                  // Staggered frosted summary card with subtle shimmer sweep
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
                                      painter: _CardShimmerPainter(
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
                                    .withValues(alpha: 0.07),
                                blurRadius: 22,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              _SuccessRow(
                                label: 'Plan',
                                value: widget.subscribeResponse?.planTitle ??
                                    (isMonthly
                                        ? 'Monthly membership'
                                        : 'Yearly membership'),
                              ),
                              Padding(
                                padding: EdgeInsets.symmetric(vertical: 14.h),
                                child: Divider(
                                  color: ZemyoraColors.inactiveDot
                                      .withValues(alpha: 0.55),
                                  height: 1,
                                ),
                              ),
                              _SuccessRow(
                                label: 'Amount paid',
                                value: widget.subscribeResponse?.amountPaid ??
                                    (isMonthly ? '₹499' : '₹4,999'),
                              ),
                              SizedBox(height: 12.h),
                              _SuccessRow(
                                label: 'Valid until',
                                value: widget.subscribeResponse?.validUntil ??
                                    (isMonthly ? '26 Jan 2027' : '26 Dec 2027'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  const Spacer(flex: 3),

                  // Staggered CTA button
                  FadeTransition(
                    opacity: _buttonFade,
                    child: SlideTransition(
                      position: _buttonSlide,
                      child: Container(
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
                              Navigator.of(context).pushReplacementNamed(
                                MyMembershipScreen.routeName,
                              );
                            },
                            borderRadius: BorderRadius.circular(28.r),
                            child: Padding(
                              padding: EdgeInsets.symmetric(horizontal: 24.w),
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  Text(
                                    'View membership',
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

class _SuccessRow extends StatelessWidget {
  final String label;
  final String value;

  const _SuccessRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12.sp,
            color: ZemyoraColors.mutedText,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 13.sp,
            fontWeight: FontWeight.w700,
            color: ZemyoraColors.headingDark,
          ),
        ),
      ],
    );
  }
}

class _AnimatedCheckPainter extends CustomPainter {
  final double progress;
  final Color color;

  const _AnimatedCheckPainter({
    required this.progress,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;

    final path = Path()
      ..moveTo(size.width * 0.16, size.height * 0.52)
      ..lineTo(size.width * 0.42, size.height * 0.78)
      ..lineTo(size.width * 0.86, size.height * 0.24);

    final metrics = path.computeMetrics();
    final paint = Paint()
      ..color = color
      ..strokeWidth = 3.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    for (final metric in metrics) {
      final extract = metric.extractPath(0, metric.length * progress);
      canvas.drawPath(extract, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _AnimatedCheckPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

class _CelebrationBurstPainter extends CustomPainter {
  final double burst;
  final double ambient;

  const _CelebrationBurstPainter({
    required this.burst,
    required this.ambient,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    // 1. Entry burst particles (sage + warm gold)
    if (burst > 0 && burst < 1.0) {
      final opacity = (1.0 - burst).clamp(0.0, 1.0);
      const count = 12;
      for (int i = 0; i < count; i++) {
        final angle = (i / count) * 2 * math.pi + 0.2;
        final dist = 54 + burst * 44;
        final pos = Offset(
          center.dx + math.cos(angle) * dist,
          center.dy + math.sin(angle) * dist,
        );
        final isGold = i.isEven;
        final paint = Paint()
          ..color = (isGold
                  ? const Color(0xFFC5A869)
                  : ZemyoraColors.forestGreen)
              .withValues(alpha: opacity * 0.85);
        final radius = isGold ? 3.2 * (1 - burst * 0.4) : 2.5 * (1 - burst * 0.3);
        canvas.drawCircle(pos, radius, paint);
      }
    }

    // 2. Gentle ambient floating 4-point sparkles
    final sparklePositions = [
      (angle: -math.pi * 0.78, dist: 76.0, phase: 0.0, gold: true),
      (angle: -math.pi * 0.22, dist: 74.0, phase: 0.33, gold: false),
      (angle: math.pi * 0.20, dist: 78.0, phase: 0.66, gold: true),
      (angle: math.pi * 0.82, dist: 72.0, phase: 0.5, gold: false),
    ];

    for (final sp in sparklePositions) {
      final wave = (math.sin((ambient + sp.phase) * 2 * math.pi) + 1) / 2;
      final alpha = (0.25 + wave * 0.55) * burst.clamp(0.0, 1.0);
      final r = 4.0 + wave * 3.0;
      final pos = Offset(
        center.dx + math.cos(sp.angle) * sp.dist,
        center.dy + math.sin(sp.angle) * (sp.dist - wave * 3.0),
      );
      _drawStar(
        canvas,
        pos,
        r,
        (sp.gold ? const Color(0xFFC5A869) : ZemyoraColors.forestGreen)
            .withValues(alpha: alpha),
      );
    }
  }

  void _drawStar(Canvas canvas, Offset c, double r, Color color) {
    final path = Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx + r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - r)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _CelebrationBurstPainter oldDelegate) {
    return oldDelegate.burst != burst || oldDelegate.ambient != ambient;
  }
}

class _CardShimmerPainter extends CustomPainter {
  final double progress;

  const _CardShimmerPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    // Subtle diagonal light sweep across the card every cycle
    final sweepPos = (progress * 2.4 - 0.6);
    if (sweepPos < -0.5 || sweepPos > 1.5) return;

    final startX = size.width * sweepPos;
    final rect = Offset.zero & size;
    final gradient = LinearGradient(
      begin: Alignment(-1.0 + sweepPos * 2, -0.5),
      end: Alignment(-0.3 + sweepPos * 2, 0.5),
      colors: [
        Colors.white.withValues(alpha: 0.0),
        Colors.white.withValues(alpha: 0.34),
        Colors.white.withValues(alpha: 0.0),
      ],
    );
    final paint = Paint()..shader = gradient.createShader(rect);
    if (startX.isFinite) {
      canvas.drawRect(rect, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _CardShimmerPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
