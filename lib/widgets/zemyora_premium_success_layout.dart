import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';

/// Reusable premium animated celebration layout for all success and completion
/// screens across the app.
///
/// Includes:
/// - Haptic feedback on open
/// - Breathing radial halo + 12 botanical sparkle particles
/// - Spring-animated concentric badge with live-drawn checkmark stroke
/// - Staggered fade + slide-up entrance for title, frosted shimmer card(s),
///   optional footnote, and action buttons
class ZemyoraPremiumSuccessLayout extends StatefulWidget {
  final String? headerTitle;
  final bool showBackButton;
  final String title;
  final String subtitle;
  final Widget summaryCard;
  final Widget? belowCard;
  final String primaryButtonLabel;
  final VoidCallback onPrimaryPressed;
  final String? secondaryButtonLabel;
  final VoidCallback? onSecondaryPressed;
  final bool secondaryAsTextLink;
  final bool scrollable;

  const ZemyoraPremiumSuccessLayout({
    super.key,
    this.headerTitle,
    this.showBackButton = true,
    required this.title,
    required this.subtitle,
    required this.summaryCard,
    this.belowCard,
    required this.primaryButtonLabel,
    required this.onPrimaryPressed,
    this.secondaryButtonLabel,
    this.onSecondaryPressed,
    this.secondaryAsTextLink = false,
    this.scrollable = false,
  });

  @override
  State<ZemyoraPremiumSuccessLayout> createState() =>
      _ZemyoraPremiumSuccessLayoutState();
}

class _ZemyoraPremiumSuccessLayoutState
    extends State<ZemyoraPremiumSuccessLayout> with TickerProviderStateMixin {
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

  @override
  void dispose() {
    _entranceController.dispose();
    _ambientController.dispose();
    super.dispose();
  }

  Widget _buildTopBar(BuildContext context) {
    if (widget.headerTitle == null && !widget.showBackButton) {
      return const SizedBox.shrink();
    }
    return SizedBox(
      height: 42.h,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (widget.showBackButton)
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
          if (widget.headerTitle != null)
            Text(
              widget.headerTitle!,
              style: TextStyle(
                fontSize: 17.sp,
                fontWeight: FontWeight.w700,
                color: ZemyoraColors.headingDark,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildHeroBadge() {
    return SizedBox(
      width: 184.w,
      height: 184.w,
      child: AnimatedBuilder(
        animation: Listenable.merge([
          _entranceController,
          _ambientController,
        ]),
        builder: (context, _) {
          final pulse = math.sin(_ambientController.value * math.pi * 2);
          final breatheScale = 1.0 + (pulse * 0.035);
          final ringOpacity = (0.28 - (pulse * 0.10)).clamp(0.08, 0.36);

          return Stack(
            alignment: Alignment.center,
            children: [
              Transform.scale(
                scale: breatheScale * (0.85 + 0.15 * _badgeScale.value),
                child: Container(
                  width: 154.w,
                  height: 154.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        ZemyoraColors.forestGreen.withValues(alpha: 0.0),
                        ZemyoraColors.sageRing.withValues(alpha: ringOpacity),
                      ],
                    ),
                  ),
                ),
              ),
              CustomPaint(
                size: Size(184.w, 184.w),
                painter: _PremiumSparklePainter(
                  progress: _burstProgress.value,
                  ambientPhase: _ambientController.value,
                ),
              ),
              ScaleTransition(
                scale: _badgeScale,
                child: Container(
                  width: 118.w,
                  height: 118.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: ZemyoraColors.sageRing.withValues(alpha: 0.78),
                    boxShadow: [
                      BoxShadow(
                        color:
                            ZemyoraColors.forestGreen.withValues(alpha: 0.14),
                        blurRadius: 24,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: Container(
                    width: 86.w,
                    height: 86.w,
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
                      size: Size(38.w, 38.w),
                      painter: _PremiumCheckPainter(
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
    );
  }

  Widget _buildTitleBlock() {
    return FadeTransition(
      opacity: _titleFade,
      child: SlideTransition(
        position: _titleSlide,
        child: Column(
          children: [
            Text(
              widget.title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 23.sp,
                fontWeight: FontWeight.w800,
                color: ZemyoraColors.headingDark,
                height: 1.18,
                letterSpacing: -0.45,
              ),
            ),
            SizedBox(height: 6.h),
            Text(
              widget.subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.sp,
                color: ZemyoraColors.mutedText,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShimmerCard() {
    return FadeTransition(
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
                        painter: _PremiumShimmerPainter(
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
            padding: EdgeInsets.all(18.w),
            decoration: BoxDecoration(
              color: const Color(0xFFFAF9F4).withValues(alpha: 0.92),
              borderRadius: BorderRadius.circular(22.r),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.95),
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: ZemyoraColors.forestGreen.withValues(alpha: 0.08),
                  blurRadius: 22,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: widget.summaryCard,
          ),
        ),
      ),
    );
  }

  Widget _buildActions() {
    return FadeTransition(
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
                    color: ZemyoraColors.forestGreen.withValues(alpha: 0.24),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Material(
                color: ZemyoraColors.forestGreen,
                borderRadius: BorderRadius.circular(28.r),
                child: InkWell(
                  onTap: widget.onPrimaryPressed,
                  borderRadius: BorderRadius.circular(28.r),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24.w),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Text(
                          widget.primaryButtonLabel,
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
            if (widget.secondaryButtonLabel != null &&
                widget.onSecondaryPressed != null) ...[
              SizedBox(height: widget.secondaryAsTextLink ? 14.h : 12.h),
              if (widget.secondaryAsTextLink)
                GestureDetector(
                  onTap: widget.onSecondaryPressed,
                  behavior: HitTestBehavior.opaque,
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 14.w,
                      vertical: 6.h,
                    ),
                    child: Text(
                      widget.secondaryButtonLabel!,
                      style: TextStyle(
                        fontSize: 13.5.sp,
                        fontWeight: FontWeight.w700,
                        color: ZemyoraColors.forestGreen,
                      ),
                    ),
                  ),
                )
              else
                SizedBox(
                  width: double.infinity,
                  height: 50.h,
                  child: OutlinedButton(
                    onPressed: widget.onSecondaryPressed,
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(
                        color: ZemyoraColors.forestGreen.withValues(alpha: 0.55),
                        width: 1.1,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(26.r),
                      ),
                    ),
                    child: Text(
                      widget.secondaryButtonLabel!,
                      style: TextStyle(
                        fontSize: 13.5.sp,
                        fontWeight: FontWeight.w700,
                        color: ZemyoraColors.headingDark,
                      ),
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;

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
            child: widget.scrollable
                ? SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(
                      20.w,
                      30.spMin,
                      20.w,
                      bottomInset > 0 ? bottomInset + 14.h : 22.h,
                    ),
                    child: Column(
                      children: [
                        _buildTopBar(context),
                        SizedBox(height: 12.h),
                        _buildHeroBadge(),
                        SizedBox(height: 8.h),
                        _buildTitleBlock(),
                        SizedBox(height: 22.h),
                        _buildShimmerCard(),
                        if (widget.belowCard != null) ...[
                          SizedBox(height: 14.h),
                          FadeTransition(
                            opacity: _cardFade,
                            child: SlideTransition(
                              position: _cardSlide,
                              child: widget.belowCard!,
                            ),
                          ),
                        ],
                        SizedBox(height: 24.h),
                        _buildActions(),
                      ],
                    ),
                  )
                : Padding(
                    padding: EdgeInsets.fromLTRB(
                      20.w,
                      30.spMin,
                      20.w,
                      bottomInset > 0 ? 12.h : 20.h,
                    ),
                    child: Column(
                      children: [
                        _buildTopBar(context),
                        const Spacer(flex: 2),
                        _buildHeroBadge(),
                        SizedBox(height: 6.h),
                        _buildTitleBlock(),
                        SizedBox(height: 20.h),
                        _buildShimmerCard(),
                        if (widget.belowCard != null) ...[
                          SizedBox(height: 14.h),
                          FadeTransition(
                            opacity: _cardFade,
                            child: SlideTransition(
                              position: _cardSlide,
                              child: widget.belowCard!,
                            ),
                          ),
                        ],
                        const Spacer(flex: 2),
                        _buildActions(),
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
class _PremiumCheckPainter extends CustomPainter {
  final double progress;
  final Color color;

  _PremiumCheckPainter({required this.progress, required this.color});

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
  bool shouldRepaint(covariant _PremiumCheckPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

/// Celebratory radial botanical sparkle particles around the badge.
class _PremiumSparklePainter extends CustomPainter {
  final double progress;
  final double ambientPhase;

  _PremiumSparklePainter({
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
  bool shouldRepaint(covariant _PremiumSparklePainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.ambientPhase != ambientPhase;
}

/// Subtle diagonal ambient shimmer sweep across the frosted summary card.
class _PremiumShimmerPainter extends CustomPainter {
  final double progress;

  _PremiumShimmerPainter({required this.progress});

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
  bool shouldRepaint(covariant _PremiumShimmerPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
