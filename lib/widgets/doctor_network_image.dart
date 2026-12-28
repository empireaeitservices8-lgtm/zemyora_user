import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Renders a doctor's profile photo from a network URL with a clean sage
/// fallback when the URL is empty or fails to load.
class DoctorNetworkImage extends StatelessWidget {
  const DoctorNetworkImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.topCenter,
    this.iconSize,
    this.backgroundColor = const Color(0xFFE7EFE3),
  });

  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final AlignmentGeometry alignment;
  final double? iconSize;
  final Color backgroundColor;

  bool get _isValidUrl =>
      imageUrl.startsWith('http://') || imageUrl.startsWith('https://');

  @override
  Widget build(BuildContext context) {
    if (!_isValidUrl) {
      return _buildFallback();
    }
    return Image.network(
      imageUrl,
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,
      errorBuilder: (_, __, ___) => _buildFallback(),
    );
  }

  Widget _buildFallback() {
    return Container(
      width: width,
      height: height,
      color: backgroundColor,
      alignment: Alignment.center,
      child: Icon(
        Icons.person_rounded,
        size: iconSize ?? 28.sp,
        color: const Color(0xFF3E634D),
      ),
    );
  }
}
