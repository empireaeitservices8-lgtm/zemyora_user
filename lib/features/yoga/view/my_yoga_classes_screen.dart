import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/yoga/model/yoga_booking_models.dart';
import 'package:zemyora/features/yoga/repo/yoga_repo.dart';
import 'package:zemyora/features/yoga/view/join_live_yoga_screen.dart';
import 'package:zemyora/features/yoga/view/live_yoga_screen.dart';
import 'package:zemyora/features/yoga/view/yoga_booking_details_screen.dart';
import 'package:zemyora/features/yoga/view/yoga_cancelled_booking_details_screen.dart';
import 'package:zemyora/features/yoga/view/yoga_class_recording_player_screen.dart';
import 'package:zemyora/features/yoga/view/yoga_completed_class_details_screen.dart';
import 'package:zemyora/utils/api_helper.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_loader.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

/// UI screen for My Yoga Classes Screen in the Yoga feature.
/// Uses APIs: GET /api/v1/yoga/bookings/.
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
  final YogaRepo _repo = YogaRepo();
  late YogaBookingStatus _selectedTab;
  List<YogaBookingItem> _bookings = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _selectedTab = widget.initialTab;
    _loadBookings();
  }

  /// Loads yoga bookings from GET /api/v1/yoga/bookings/?tab={upcoming|completed|cancelled}.
  Future<void> _loadBookings({YogaBookingStatus? tab}) async {
    final targetTab = tab ?? _selectedTab;
    setState(() {
      _selectedTab = targetTab;
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final fetched = await _repo.getYogaBookings(tab: targetTab);
      if (!mounted) return;
      setState(() => _bookings = fetched);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = ApiHelper.extractError(
          e,
          fallback: 'Unable to load yoga classes.',
        );
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = _bookings;

    return Scaffold(
      body: ZemyoraLoadingOverlay(
        isLoading: _isLoading,
        child: ZemyoraBackground(
          child: SafeArea(
            child: Column(
              children: [
                const ZemyoraPageHeader(title: 'My yoga classes'),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 6.h),
                  child: Row(
                    children: YogaBookingStatus.values.map((tab) {
                      final selected = _selectedTab == tab;
                      final label =
                          tab.name[0].toUpperCase() + tab.name.substring(1);
                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 4.w),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(24.r),
                            onTap: () {
                              if (_selectedTab != tab) {
                                _loadBookings(tab: tab);
                              }
                            },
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
                  child: RefreshIndicator(
                    color: ZemyoraColors.forestGreen,
                    onRefresh: _loadBookings,
                    child: _errorMessage != null && _bookings.isEmpty
                        ? ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: EdgeInsets.fromLTRB(20.w, 24.h, 20.w, 20.h),
                            children: [
                              ZemyoraCard(
                                child: Column(
                                  children: [
                                    Text(
                                      _errorMessage!,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 13.sp,
                                        color: ZemyoraColors.headingDark,
                                      ),
                                    ),
                                    SizedBox(height: 8.h),
                                    TextButton(
                                      onPressed: _loadBookings,
                                      child: const Text(
                                        'Retry',
                                        style: TextStyle(
                                          color: ZemyoraColors.forestGreen,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          )
                        : (!_isLoading && items.isEmpty)
                            ? ListView(
                                physics: const AlwaysScrollableScrollPhysics(),
                                padding:
                                    EdgeInsets.fromLTRB(20.w, 24.h, 20.w, 20.h),
                                children: [
                                  ZemyoraCard(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 18.w,
                                      vertical: 28.h,
                                    ),
                                    child: Column(
                                      children: [
                                        Icon(
                                          Icons.self_improvement_rounded,
                                          size: 34.sp,
                                          color: ZemyoraColors.mutedText,
                                        ),
                                        SizedBox(height: 8.h),
                                        Text(
                                          'No ${_selectedTab.name} classes',
                                          style: TextStyle(
                                            fontSize: 14.5.sp,
                                            fontWeight: FontWeight.w700,
                                            color: ZemyoraColors.headingDark,
                                          ),
                                        ),
                                        SizedBox(height: 4.h),
                                        Text(
                                          'Your ${_selectedTab.name} live yoga sessions will appear here.',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontSize: 12.sp,
                                            color: ZemyoraColors.mutedText,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              )
                            : ListView.builder(
                                physics: const AlwaysScrollableScrollPhysics(
                                  parent: BouncingScrollPhysics(),
                                ),
                                padding:
                                    EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 20.h),
                                itemCount: items.length,
                                itemBuilder: (context, index) {
                                  final b = items[index];
                                  return Padding(
                                    padding: EdgeInsets.only(bottom: 12.h),
                                    child: ZemyoraCard(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Container(
                                                width: 52.w,
                                                height: 52.w,
                                                decoration: BoxDecoration(
                                                  color:
                                                      const Color(0xFFE9EEDF),
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          14.r),
                                                ),
                                                child: Icon(
                                                  Icons
                                                      .self_improvement_rounded,
                                                  color:
                                                      ZemyoraColors.forestGreen,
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
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        color: ZemyoraColors
                                                            .headingDark,
                                                      ),
                                                    ),
                                                    Text(
                                                      'with ${b.yogaClass.instructor}',
                                                      style: TextStyle(
                                                        fontSize: 12.sp,
                                                        color: ZemyoraColors
                                                            .mutedText,
                                                      ),
                                                    ),
                                                    SizedBox(height: 4.h),
                                                    Text(
                                                      '${b.yogaClass.dateLabel} • ${b.yogaClass.timeLabel}',
                                                      style: TextStyle(
                                                        fontSize: 11.5.sp,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: ZemyoraColors
                                                            .bodyDark,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                          SizedBox(height: 10.h),
                                          ZemyoraStatusPill(
                                            label: b.status ==
                                                    YogaBookingStatus.upcoming
                                                ? (b.isReadyToJoin
                                                    ? 'Ready to join'
                                                    : 'Confirmed')
                                                : (b.status ==
                                                        YogaBookingStatus
                                                            .completed
                                                    ? 'Completed'
                                                    : 'Cancelled'),
                                            backgroundColor: b.status ==
                                                    YogaBookingStatus.cancelled
                                                ? const Color(0xFFF7E4E4)
                                                : const Color(0xFFE9EEDF),
                                            textColor: b.status ==
                                                    YogaBookingStatus.cancelled
                                                ? const Color(0xFF9E3B3B)
                                                : ZemyoraColors.forestGreen,
                                          ),
                                          SizedBox(height: 12.h),
                                          Row(
                                            children: [
                                              Expanded(
                                                child: OutlinedButton(
                                                  onPressed: () async {
                                                    if (b.status ==
                                                        YogaBookingStatus
                                                            .upcoming) {
                                                      await Navigator.of(
                                                              context)
                                                          .pushNamed(
                                                        YogaBookingDetailsScreen
                                                            .routeName,
                                                        arguments: b,
                                                      );
                                                    } else if (b.status ==
                                                        YogaBookingStatus
                                                            .completed) {
                                                      await Navigator.of(
                                                              context)
                                                          .pushNamed(
                                                        YogaCompletedClassDetailsScreen
                                                            .routeName,
                                                        arguments: b,
                                                      );
                                                    } else {
                                                      await Navigator.of(
                                                              context)
                                                          .pushNamed(
                                                        YogaCancelledBookingDetailsScreen
                                                            .routeName,
                                                        arguments: b,
                                                      );
                                                    }
                                                    if (mounted) {
                                                      _loadBookings();
                                                    }
                                                  },
                                                  style:
                                                      OutlinedButton.styleFrom(
                                                    foregroundColor:
                                                        ZemyoraColors
                                                            .headingDark,
                                                    side: BorderSide(
                                                      color: ZemyoraColors
                                                          .forestGreen
                                                          .withValues(
                                                              alpha: 0.45),
                                                    ),
                                                    shape:
                                                        RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              20.r),
                                                    ),
                                                  ),
                                                  child: const Text(
                                                    'View details',
                                                    style: TextStyle(
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              SizedBox(width: 10.w),
                                              Expanded(
                                                child: ElevatedButton(
                                                  onPressed: () async {
                                                    if (b.status ==
                                                        YogaBookingStatus
                                                            .upcoming) {
                                                      await Navigator.of(
                                                              context)
                                                          .pushNamed(
                                                        JoinLiveYogaScreen
                                                            .routeName,
                                                        arguments: b,
                                                      );
                                                    } else if (b.status ==
                                                        YogaBookingStatus
                                                            .completed) {
                                                      await Navigator.of(
                                                              context)
                                                          .pushNamed(
                                                        YogaClassRecordingPlayerScreen
                                                            .routeName,
                                                        arguments:
                                                            YogaRecordedClassItem(
                                                          id: b.yogaClass.id,
                                                          title:
                                                              b.yogaClass.title,
                                                          instructor: b
                                                              .yogaClass
                                                              .instructor,
                                                          durationLabel: b
                                                              .yogaClass
                                                              .durationLabel,
                                                          level:
                                                              b.yogaClass.level,
                                                          progress: 0.0,
                                                          description: b
                                                              .yogaClass
                                                              .description,
                                                        ),
                                                      );
                                                    } else {
                                                      await Navigator.of(
                                                              context)
                                                          .pushNamed(
                                                        LiveYogaScreen
                                                            .routeName,
                                                      );
                                                    }
                                                    if (mounted) {
                                                      _loadBookings();
                                                    }
                                                  },
                                                  style:
                                                      ElevatedButton.styleFrom(
                                                    backgroundColor:
                                                        ZemyoraColors
                                                            .forestGreen,
                                                    foregroundColor:
                                                        Colors.white,
                                                    elevation: 0,
                                                    shape:
                                                        RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              20.r),
                                                    ),
                                                  ),
                                                  child: Text(
                                                    b.status ==
                                                            YogaBookingStatus
                                                                .upcoming
                                                        ? 'Join class'
                                                        : (b.status ==
                                                                YogaBookingStatus
                                                                    .completed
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
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 20.h),
                  child: ZemyoraPrimaryButton(
                    label: 'Explore live classes',
                    onPressed: () async {
                      await Navigator.of(context)
                          .pushNamed(LiveYogaScreen.routeName);
                      if (mounted) _loadBookings();
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
