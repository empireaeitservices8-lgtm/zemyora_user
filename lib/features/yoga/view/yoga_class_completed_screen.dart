import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/yoga/model/yoga_booking_models.dart';
import 'package:zemyora/features/yoga/view/live_yoga_screen.dart';
import 'package:zemyora/features/yoga/view/my_yoga_classes_screen.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_premium_success_layout.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

/// UI screen for Yoga Class Completed Screen in the Yoga feature.
class YogaClassCompletedScreen extends StatelessWidget {
  static const String routeName = '/yoga-class-completed';

  final YogaBookingItem booking;

  const YogaClassCompletedScreen({
    super.key,
    required this.booking,
  });

  @override
  Widget build(BuildContext context) {
    final firstName = booking.participant.trim().split(' ').first;
    final greeting =
        firstName.isNotEmpty && firstName.toLowerCase() != 'myself'
            ? 'Well done, $firstName!'
            : 'Well done!';

    return ZemyoraPremiumSuccessLayout(
      headerTitle: 'Class completed',
      title: greeting,
      subtitle: 'Your live yoga session has ended.',
      summaryCard: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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
                  Icons.self_improvement_rounded,
                  size: 24.sp,
                  color: ZemyoraColors.forestGreen,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      booking.yogaClass.title,
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w800,
                        color: ZemyoraColors.headingDark,
                      ),
                    ),
                    Text(
                      booking.yogaClass.instructor,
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
          Divider(
            color: const Color(0xFFE3E8DC),
            height: 20.h,
          ),
          ZemyoraInfoRow(
            label: 'Session length',
            value: booking.yogaClass.durationLabel,
          ),
          ZemyoraInfoRow(
            label: 'Your attendance',
            value: booking.yogaClass.durationLabel,
          ),
        ],
      ),
      primaryButtonLabel: 'My yoga classes',
      onPrimaryPressed: () {
        Navigator.of(context).pushNamedAndRemoveUntil(
          MyYogaClassesScreen.routeName,
          (route) => route.isFirst,
        );
      },
      secondaryButtonLabel: 'Back to yoga',
      onSecondaryPressed: () {
        Navigator.of(context).pushNamedAndRemoveUntil(
          LiveYogaScreen.routeName,
          (route) => route.isFirst,
        );
      },
    );
  }
}
