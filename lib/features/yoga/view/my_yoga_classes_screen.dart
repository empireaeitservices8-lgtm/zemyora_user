import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/yoga/model/yoga_booking_models.dart';
import 'package:zemyora/features/yoga/view/join_live_yoga_screen.dart';
import 'package:zemyora/features/yoga/view/live_yoga_screen.dart';
import 'package:zemyora/features/yoga/view/yoga_booking_details_screen.dart';
import 'package:zemyora/features/yoga/view/yoga_cancelled_booking_details_screen.dart';
import 'package:zemyora/features/yoga/view/yoga_class_recording_player_screen.dart';
import 'package:zemyora/features/yoga/view/yoga_completed_class_details_screen.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

/// UI screen for My Yoga Classes Screen in the Yoga feature.
class MyYogaClassesScreen extends StatefulWidget {
  static const String routeName = '/my-yoga-classes';

  final YogaBookingStatus initialTab;

  const MyYogaClassesScreen({
    super.key,
    this.initialTab = YogaBookingStatus.upcoming,
  });

  @override
  State<MyYogaClassesScreen> createState() => _MyYogaClassesScreenState();
}

class _MyYogaClassesScreenState extends State<MyYogaClassesScreen> {
  late YogaBookingStatus _selectedTab;

  @override
  void initState() {
    super.initState();
    _selectedTab = widget.initialTab;
  }

  @override
  Widget build(BuildContext context) {
    final items = YogaBookingItem.defaults
        .where((b) => b.status == _selectedTab)
        .toList();

    return Scaffold(
      body: ZemyoraBackground(
        child: SafeArea(
          child: Column(
            children: [
              const ZemyoraPageHeader(title: 'My yoga classes'),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 6.h),
                child: Row(
                  children: YogaBookingStatus.values.map((tab) {
                    final selected = _selectedTab == tab;
                    final label = tab.name[0].toUpperCase() +
                        tab.name.substring(1);
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 4.w),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(24.r),
                          onTap: () => setState(() => _selectedTab = tab),
                          child: Container(
                            padding: EdgeInsets.symmetric(vertical: 10.h),
                            decoration: BoxDecoration(
                              color: selected
                                  ? ZemyoraColors.forestGreen
                                  : Colors.white.withValues(alpha: 0.85),
                              borderRadius: BorderRadius.circular(24.r),
                              border: Border.all(
                                color: selected
                                    ? ZemyoraColors.forestGreen
                                    : const Color(0xFFE3E8DC),
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              label,
                              style: TextStyle(
                                fontSize: 12.5.sp,
                                fontWeight: FontWeight.w700,
                                color: selected
                                    ? Colors.white
                                    : ZemyoraColors.bodyDark,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 20.h),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final b = items[index];
                    return Padding(
                      padding: EdgeInsets.only(bottom: 12.h),
                      child: ZemyoraCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 52.w,
                                  height: 52.w,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE9EEDF),
                                    borderRadius: BorderRadius.circular(14.r),
                                  ),
                                  child: Icon(
                                    Icons.self_improvement_rounded,
                                    color: ZemyoraColors.forestGreen,
                                    size: 26.sp,
                                  ),
                                ),
                                SizedBox(width: 12.w),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        b.yogaClass.title,
                                        style: TextStyle(
                                          fontSize: 15.sp,
                                          fontWeight: FontWeight.w700,
                                          color: ZemyoraColors.headingDark,
                                        ),
                                      ),
                                      Text(
                                        'with ${b.yogaClass.instructor}',
                                        style: TextStyle(
                                          fontSize: 12.sp,
                                          color: ZemyoraColors.mutedText,
                                        ),
                                      ),
                                      SizedBox(height: 4.h),
                                      Text(
                                        '${b.yogaClass.dateLabel} • ${b.yogaClass.timeLabel}',
                                        style: TextStyle(
                                          fontSize: 11.5.sp,
                                          fontWeight: FontWeight.w600,
                                          color: ZemyoraColors.bodyDark,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 10.h),
                            ZemyoraStatusPill(
                              label: b.status == YogaBookingStatus.upcoming
                                  ? (b.isReadyToJoin
                                      ? 'Ready to join'
                                      : 'Confirmed')
                                  : (b.status == YogaBookingStatus.completed
                                      ? 'Completed'
                                      : 'Cancelled'),
                              backgroundColor:
                                  b.status == YogaBookingStatus.cancelled
                                      ? const Color(0xFFF7E4E4)
                                      : const Color(0xFFE9EEDF),
                              textColor:
                                  b.status == YogaBookingStatus.cancelled
                                      ? const Color(0xFF9E3B3B)
                                      : ZemyoraColors.forestGreen,
                            ),
                            SizedBox(height: 12.h),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton(
                                    onPressed: () {
                                      if (b.status ==
                                          YogaBookingStatus.upcoming) {
                                        Navigator.of(context).pushNamed(
                                          YogaBookingDetailsScreen.routeName,
                                          arguments: b,
                                        );
                                      } else if (b.status ==
                                          YogaBookingStatus.completed) {
                                        Navigator.of(context).pushNamed(
                                          YogaCompletedClassDetailsScreen
                                              .routeName,
                                          arguments: b,
                                        );
                                      } else {
                                        Navigator.of(context).pushNamed(
                                          YogaCancelledBookingDetailsScreen
                                              .routeName,
                                          arguments: b,
                                        );
                                      }
                                    },
                                    style: OutlinedButton.styleFrom(
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(20.r),
                                      ),
                                    ),
                                    child: const Text('View details'),
                                  ),
                                ),
                                SizedBox(width: 10.w),
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: () {
                                      if (b.status ==
                                          YogaBookingStatus.upcoming) {
                                        Navigator.of(context).pushNamed(
                                          JoinLiveYogaScreen.routeName,
                                          arguments: b,
                                        );
                                      } else if (b.status ==
                                          YogaBookingStatus.completed) {
                                        Navigator.of(context).pushNamed(
                                          YogaClassRecordingPlayerScreen
                                              .routeName,
                                          arguments:
                                              YogaRecordedClassItem.defaults[0],
                                        );
                                      } else {
                                        Navigator.of(context).pushNamed(
                                          LiveYogaScreen.routeName,
                                        );
                                      }
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor:
                                          ZemyoraColors.forestGreen,
                                      foregroundColor: Colors.white,
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(20.r),
                                      ),
                                    ),
                                    child: Text(
                                      b.status == YogaBookingStatus.upcoming
                                          ? 'Join class'
                                          : (b.status ==
                                                  YogaBookingStatus.completed
                                              ? 'Watch recording'
                                              : 'Book again'),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 20.h),
                child: ZemyoraPrimaryButton(
                  label: 'Explore live classes',
                  onPressed: () {
                    Navigator.of(context).pushNamed(LiveYogaScreen.routeName);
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
