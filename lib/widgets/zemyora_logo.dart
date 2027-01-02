import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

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

const String kZemyoraLogoAsset = 'assets/images/zemyora_app_logo.png';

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

    return Container(
      width: outerSize,
      height: outerSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: ZemyoraColors.outerBadgeRing,
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF3E5F4A).withValues(alpha: 0.08),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Transform.scale(
        scale: 1.30,
        child: Image.asset(
          kZemyoraLogoAsset,
          width: outerSize,
          height: outerSize,
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}

/// Compact circular Zemyora logo mark used in headers across all app screens.
class ZemyoraLogoMark extends StatelessWidget {
  final double? size;

  const ZemyoraLogoMark({
    super.key,
    this.size,
  });

  @override
  Widget build(BuildContext context) {
    final markSize = size ?? 28.w;
    return Container(
      width: markSize,
      height: markSize,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: ZemyoraColors.outerBadgeRing,
      ),
      clipBehavior: Clip.antiAlias,
      child: Transform.scale(
        scale: 1.32,
        child: Image.asset(
          kZemyoraLogoAsset,
          width: markSize,
          height: markSize,
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}
