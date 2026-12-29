import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';

/// Top header bar with circular back button, centered title, and optional trailing widget.
class ZemyoraPageHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onBack;
  final Widget? trailing;
  final bool darkOverlay;

  const ZemyoraPageHeader({
    super.key,
    required this.title,
    this.onBack,
    this.trailing,
    this.darkOverlay = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
      child: Row(
        children: [
          _CircleIconButton(
            icon: Icons.arrow_back_rounded,
            onTap: onBack ?? () => Navigator.of(context).maybePop(),
            darkOverlay: darkOverlay,
          ),
          Expanded(
            child: Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w700,
                color: darkOverlay ? Colors.white : ZemyoraColors.headingDark,
              ),
            ),
          ),
          if (trailing != null) trailing! else SizedBox(width: 40.w),
        ],
      ),
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool darkOverlay;

  const _CircleIconButton({
    required this.icon,
    required this.onTap,
    this.darkOverlay = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: darkOverlay
          ? Colors.white.withValues(alpha: 0.2)
          : Colors.white.withValues(alpha: 0.9),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 40.w,
          height: 40.w,
          child: Icon(
            icon,
            size: 20.sp,
            color: darkOverlay ? Colors.white : ZemyoraColors.headingDark,
          ),
        ),
      ),
    );
  }
}

/// Standard Zemyora elevated/bordered card container.
class ZemyoraCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final Color? color;
  final double? radius;
  final VoidCallback? onTap;
  final BorderSide? borderSide;

  const ZemyoraCard({
    super.key,
    required this.child,
    this.padding,
    this.color,
    this.radius,
    this.onTap,
    this.borderSide,
  });

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(radius ?? 20.r);
    final card = Container(
      width: double.infinity,
      padding: padding ?? EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: color ?? const Color(0xFFFAF9F4).withValues(alpha: 0.92),
        borderRadius: borderRadius,
        border: Border.fromBorderSide(
          borderSide ??
              const BorderSide(
                color: Color(0xFFE3E8DC),
                width: 1,
              ),
        ),
        boxShadow: [
          BoxShadow(
            color: ZemyoraColors.forestGreen.withValues(alpha: 0.04),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: child,
      ),
    );

    if (onTap == null) return card;
    return Material(
      color: Colors.transparent,
      borderRadius: borderRadius,
      child: InkWell(
        borderRadius: borderRadius,
        onTap: onTap,
        child: card,
      ),
    );
  }
}

/// Primary forest-green pill CTA button with optional trailing arrow.
class ZemyoraPrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool showArrow;
  final Color? backgroundColor;

  const ZemyoraPrimaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.showArrow = true,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52.h,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor ?? ZemyoraColors.forestGreen,
          disabledBackgroundColor: ZemyoraColors.inactiveDot,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28.r),
          ),
          padding: EdgeInsets.symmetric(horizontal: 20.w),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (showArrow) ...[
              SizedBox(width: 8.w),
              Icon(Icons.arrow_forward_rounded, size: 18.sp),
            ],
          ],
        ),
      ),
    );
  }
}

/// Secondary outlined pill button.
class ZemyoraOutlinedButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final Color? borderColor;
  final Color? textColor;

  const ZemyoraOutlinedButton({
    super.key,
    required this.label,
    this.onPressed,
    this.borderColor,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 50.h,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: textColor ?? ZemyoraColors.headingDark,
          side: BorderSide(
            color: borderColor ?? const Color(0xFFD2D8CC),
            width: 1.2,
          ),
          backgroundColor: Colors.white.withValues(alpha: 0.65),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28.r),
          ),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

/// Destructive maroon pill button (Cancel, Leave, End).
class ZemyoraDestructiveButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;

  const ZemyoraDestructiveButton({
    super.key,
    required this.label,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return ZemyoraPrimaryButton(
      label: label,
      onPressed: onPressed,
      showArrow: false,
      backgroundColor: const Color(0xFF9E3B3B),
    );
  }
}

/// Status badge pill.
class ZemyoraStatusPill extends StatelessWidget {
  final String label;
  final Color? backgroundColor;
  final Color? textColor;

  const ZemyoraStatusPill({
    super.key,
    required this.label,
    this.backgroundColor,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: backgroundColor ?? const Color(0xFFE9EEDF),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11.sp,
          fontWeight: FontWeight.w700,
          color: textColor ?? ZemyoraColors.forestGreen,
        ),
      ),
    );
  }
}

/// Concentric circular icon badge used on confirmation & completion screens.
class ZemyoraSuccessIconBadge extends StatelessWidget {
  final IconData icon;
  final Color? iconColor;
  final double? size;

  const ZemyoraSuccessIconBadge({
    super.key,
    this.icon = Icons.check_rounded,
    this.iconColor,
    this.size,
  });

  @override
  Widget build(BuildContext context) {
    final outer = size ?? 92.w;
    return Container(
      width: outer,
      height: outer,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFFE4EAC8).withValues(alpha: 0.7),
      ),
      alignment: Alignment.center,
      child: Container(
        width: outer * 0.74,
        height: outer * 0.74,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: Color(0xFFF6F8EE),
        ),
        alignment: Alignment.center,
        child: Icon(
          icon,
          size: outer * 0.34,
          color: iconColor ?? ZemyoraColors.forestGreen,
        ),
      ),
    );
  }
}

/// Key-value row inside summary/details cards.
class ZemyoraInfoRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const ZemyoraInfoRow({
    super.key,
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 5.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12.5.sp,
                color: ZemyoraColors.mutedText,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 13.sp,
                color: valueColor ?? ZemyoraColors.headingDark,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Section heading text.
class ZemyoraSectionTitle extends StatelessWidget {
  final String title;
  final Widget? trailing;

  const ZemyoraSectionTitle({
    super.key,
    required this.title,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 15.sp,
              fontWeight: FontWeight.w800,
              color: ZemyoraColors.headingDark,
            ),
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}
