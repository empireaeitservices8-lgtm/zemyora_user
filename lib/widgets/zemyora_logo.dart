import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

class ZemyoraColors {
  ZemyoraColors._();

  static const Color forestGreen = Color(0xFF3E5F4A);
  static const Color headingDark = Color(0xFF1F2722);
  static const Color bodyDark = Color(0xFF353E38);
  static const Color mutedText = Color(0xFF707771);
  static const Color inactiveDot = Color(0xFFD9DDD4);
  static const Color outerBadgeRing = Color(0xFFF8FBEA);
  static const Color sageRing = Color(0xFFE4EAC8);
  static const Color creamBadge = Color(0xFFF4F5E5);
}

/// Large circular concentric badge with the Zemyora botanical emblem
/// used on the Splash and Onboarding screens.
class ZemyoraLogoBadge extends StatelessWidget {
  final double? size;

  const ZemyoraLogoBadge({
    super.key,
    this.size,
  });

  @override
  Widget build(BuildContext context) {
    final outerSize = size ?? 168.w;
    final middleSize = outerSize * 0.87;
    final innerSize = outerSize * 0.75;

    return Container(
      width: outerSize,
      height: outerSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: ZemyoraColors.outerBadgeRing,
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF3E5F4A).withValues(alpha: 0.06),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Container(
        width: middleSize,
        height: middleSize,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: ZemyoraColors.sageRing,
        ),
        alignment: Alignment.center,
        child: Container(
          width: innerSize,
          height: innerSize,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: ZemyoraColors.creamBadge,
          ),
          padding: EdgeInsets.all(outerSize * 0.08),
          child: SvgPicture.asset(
            'assets/svgs/zemyora_logo.svg',
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }
}

/// Compact Zemyora logo mark used in the Get Started screen header.
class ZemyoraLogoMark extends StatelessWidget {
  final double? size;

  const ZemyoraLogoMark({
    super.key,
    this.size,
  });

  @override
  Widget build(BuildContext context) {
    final markSize = size ?? 28.w;
    return SizedBox(
      width: markSize,
      height: markSize,
      child: SvgPicture.asset(
        'assets/svgs/zemyora_logo.svg',
        fit: BoxFit.contain,
      ),
    );
  }
}
