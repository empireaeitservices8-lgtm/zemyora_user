import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/yoga/model/yoga_booking_models.dart';
import 'package:zemyora/features/yoga/view/live_yoga_screen.dart';
import 'package:zemyora/features/yoga/view/yoga_class_details_screen.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

/// UI screen for Instructor Profile Screen in the Yoga feature.
class InstructorProfileScreen extends StatelessWidget {
  static const String routeName = '/instructor-profile';

  final String instructorName;

  const InstructorProfileScreen({
    super.key,
    this.instructorName = 'Anjali Menon',
  });

  @override
  Widget build(BuildContext context) {
    final upcoming = YogaLiveClassItem.defaults
        .where((c) => c.instructor == instructorName)
        .toList();

    return Scaffold(
      body: ZemyoraBackground(
        child: SafeArea(
          child: Column(
            children: [
              const ZemyoraPageHeader(title: 'Instructor profile'),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 24.h),
                  children: [
                    Container(
                      height: 170.h,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(22.r),
                        gradient: const LinearGradient(
                          colors: [Color(0xFF3E5F4A), Color(0xFF6B8E76)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      child: Center(
                        child: CircleAvatar(
                          radius: 44.r,
                          backgroundColor: Colors.white.withValues(alpha: 0.2),
                          child: Icon(
                            Icons.self_improvement_rounded,
                            size: 46.sp,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 14.h),
                    ZemyoraCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            instructorName,
                            style: TextStyle(
                              fontSize: 19.sp,
                              fontWeight: FontWeight.w800,
                              color: ZemyoraColors.headingDark,
                            ),
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            'Hatha & gentle yoga instructor',
                            style: TextStyle(
                              fontSize: 13.sp,
                              color: ZemyoraColors.mutedText,
                            ),
                          ),
                          SizedBox(height: 6.h),
                          const ZemyoraStatusPill(label: 'English • Malayalam'),
                        ],
                      ),
                    ),
                    SizedBox(height: 16.h),
                    ZemyoraSectionTitle(
                      title: 'About ${instructorName.split(' ').first}',
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      'Guides slow, mindful movement and breathwork designed to support everyday calm and sustainable mobility.',
                      style: TextStyle(
                        fontSize: 13.5.sp,
                        height: 1.45,
                        color: ZemyoraColors.bodyDark,
                      ),
                    ),
                    SizedBox(height: 16.h),
                    const ZemyoraSectionTitle(title: 'Upcoming classes'),
                    SizedBox(height: 8.h),
                    ...upcoming.map(
                      (c) => Padding(
                        padding: EdgeInsets.only(bottom: 10.h),
                        child: ZemyoraCard(
                          onTap: () {
                            Navigator.of(context).pushReplacementNamed(
                              YogaClassDetailsScreen.routeName,
                              arguments: c,
                            );
                          },
                          child: Row(
                            children: [
                              Container(
                                width: 42.w,
                                height: 42.w,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE9EEDF),
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                                child: Icon(
                                  Icons.self_improvement_rounded,
                                  color: ZemyoraColors.forestGreen,
                                  size: 22.sp,
                                ),
                              ),
                              SizedBox(width: 12.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      c.title,
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.w700,
                                        color: ZemyoraColors.headingDark,
                                      ),
                                    ),
                                    Text(
                                      '${c.dateLabel} • ${c.timeLabel}',
                                      style: TextStyle(
                                        fontSize: 12.sp,
                                        color: ZemyoraColors.mutedText,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(Icons.chevron_right_rounded),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 20.h),
                child: ZemyoraPrimaryButton(
                  label: 'View all live classes',
                  onPressed: () {
                    Navigator.of(context)
                        .pushReplacementNamed(LiveYogaScreen.routeName);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
