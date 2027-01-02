import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/meditation/model/meditation_models.dart';
import 'package:zemyora/features/meditation/repo/meditation_repo.dart';
import 'package:zemyora/features/meditation/view/book_meditation_screen.dart';
import 'package:zemyora/features/meditation/view/join_live_meditation_screen.dart';
import 'package:zemyora/features/meditation/view/live_meditation_screen.dart';
import 'package:zemyora/features/meditation/view/meditation_booking_details_screen.dart';
import 'package:zemyora/features/meditation/view/meditation_cancelled_booking_screen.dart';
import 'package:zemyora/features/meditation/view/meditation_completed_class_screen.dart';
import 'package:zemyora/features/meditation/view/meditation_player_screen.dart';
import 'package:zemyora/utils/api_helper.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_loader.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

/// UI screen for My Meditation Sessions Screen in the Meditation feature.
/// Uses APIs: GET /api/v1/yoga/bookings/?tab={upcoming|completed|cancelled}.
class MyMeditationSessionsScreen extends StatefulWidget {
  static const String routeName = '/my-meditation-sessions';

  final MeditationBookingStatus initialTab;

  const MyMeditationSessionsScreen({
    super.key,
    this.initialTab = MeditationBookingStatus.upcoming,
  });

  @override
  State<MyMeditationSessionsScreen> createState() =>
      _MyMeditationSessionsScreenState();
}

class _MyMeditationSessionsScreenState
    extends State<MyMeditationSessionsScreen> {
  final MeditationRepo _repo = MeditationRepo();

  late MeditationBookingStatus _selectedTab;
  List<MeditationBookingItem> _items = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _selectedTab = widget.initialTab;
    _loadBookings();
  }

  /// Fetches meditation bookings for the selected tab via GET /api/v1/yoga/bookings/?tab=...
  Future<void> _loadBookings() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final list = await _repo.getMeditationBookings(tab: _selectedTab);
      if (!mounted) return;
      setState(() => _items = list);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = ApiHelper.extractError(
          e,
          fallback: 'Unable to load your meditation sessions.',
        );
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _selectTab(MeditationBookingStatus tab) {
    if (_selectedTab == tab) return;
    setState(() => _selectedTab = tab);
    _loadBookings();
  }

  @override
  Widget build(BuildContext context) {
    final items = _items;

    return Scaffold(
      body: ZemyoraLoadingOverlay(
        isLoading: _isLoading,
        child: ZemyoraBackground(
          child: SafeArea(
            child: Column(
              children: [
                const ZemyoraPageHeader(title: 'My meditation sessions'),
                Padding(
                  padding:
                      EdgeInsets.symmetric(horizontal: 20.w, vertical: 6.h),
                  child: Row(
                    children: MeditationBookingStatus.values.map((tab) {
                      final selected = _selectedTab == tab;
                      final label = tab.name[0].toUpperCase() +
                          tab.name.substring(1);
                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 4.w),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(24.r),
                            onTap: () => _selectTab(tab),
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
                    child: _errorMessage != null && items.isEmpty
                        ? ListView(
                            padding: EdgeInsets.fromLTRB(
                                20.w, 24.h, 20.w, 20.h),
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
                                    SizedBox(height: 10.h),
                                    ZemyoraPrimaryButton(
                                      label: 'Retry',
                                      showArrow: false,
                                      onPressed: _loadBookings,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          )
                        : !_isLoading && items.isEmpty
                            ? ListView(
                                padding: EdgeInsets.fromLTRB(
                                    20.w, 48.h, 20.w, 20.h),
                                children: [
                                  Center(
                                    child: Text(
                                      'No ${_selectedTab.name} meditation sessions.',
                                      style: TextStyle(
                                        fontSize: 13.5.sp,
                                        color: ZemyoraColors.mutedText,
                                      ),
                                    ),
                                  ),
                                ],
                              )
                            : ListView.builder(
                                padding: EdgeInsets.fromLTRB(
                                    20.w, 12.h, 20.w, 20.h),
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
                                          Text(
                                            b.session.title,
                                            style: TextStyle(
                                              fontSize: 15.sp,
                                              fontWeight: FontWeight.w700,
                                              color: ZemyoraColors.headingDark,
                                            ),
                                          ),
                                          Text(
                                            '${b.session.instructor} • ${b.session.dateLabel} • ${b.session.timeLabel}',
                                            style: TextStyle(
                                              fontSize: 12.sp,
                                              color: ZemyoraColors.mutedText,
                                            ),
                                          ),
                                          SizedBox(height: 8.h),
                                          ZemyoraStatusPill(
                                            label: b.status ==
                                                    MeditationBookingStatus
                                                        .upcoming
                                                ? 'Confirmed'
                                                : (b.status ==
                                                        MeditationBookingStatus
                                                            .completed
                                                    ? 'Completed'
                                                    : 'Cancelled'),
                                            backgroundColor: b.status ==
                                                    MeditationBookingStatus
                                                        .cancelled
                                                ? const Color(0xFFF7E4E4)
                                                : const Color(0xFFE9EEDF),
                                            textColor: b.status ==
                                                    MeditationBookingStatus
                                                        .cancelled
                                                ? const Color(0xFF9E3B3B)
                                                : ZemyoraColors.forestGreen,
                                          ),
                                          SizedBox(height: 12.h),
                                          Row(
                                            children: [
                                              Expanded(
                                                child: OutlinedButton(
                                                  style:
                                                      OutlinedButton.styleFrom(
                                                    foregroundColor:
                                                        ZemyoraColors
                                                            .headingDark,
                                                    side: const BorderSide(
                                                      color: Color(0xFFCDD6C4),
                                                    ),
                                                  ),
                                                  onPressed: () {
                                                    if (b.status ==
                                                        MeditationBookingStatus
                                                            .upcoming) {
                                                      Navigator.of(context)
                                                          .pushNamed(
                                                        MeditationBookingDetailsScreen
                                                            .routeName,
                                                        arguments: b,
                                                      )
                                                          .then((_) {
                                                        if (mounted) {
                                                          _loadBookings();
                                                        }
                                                      });
                                                    } else if (b.status ==
                                                        MeditationBookingStatus
                                                            .completed) {
                                                      Navigator.of(context)
                                                          .pushNamed(
                                                        MeditationCompletedClassScreen
                                                            .routeName,
                                                        arguments: b,
                                                      );
                                                    } else {
                                                      Navigator.of(context)
                                                          .pushNamed(
                                                        MeditationCancelledBookingScreen
                                                            .routeName,
                                                        arguments: b,
                                                      );
                                                    }
                                                  },
                                                  child: const Text(
                                                    'View details',
                                                    style: TextStyle(
                                                      color: ZemyoraColors
                                                          .headingDark,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              SizedBox(width: 10.w),
                                              Expanded(
                                                child: ElevatedButton(
                                                  onPressed: () {
                                                    if (b.status ==
                                                        MeditationBookingStatus
                                                            .upcoming) {
                                                      Navigator.of(context)
                                                          .pushNamed(
                                                        JoinLiveMeditationScreen
                                                            .routeName,
                                                        arguments: b,
                                                      );
                                                    } else if (b.status ==
                                                        MeditationBookingStatus
                                                            .completed) {
                                                      Navigator.of(context)
                                                          .pushNamed(
                                                        MeditationPlayerScreen
                                                            .routeName,
                                                        arguments:
                                                            MeditationRecordedItem(
                                                          id: b.session.id,
                                                          title:
                                                              b.session.title,
                                                          instructor: b.session
                                                              .instructor,
                                                          durationLabel: b
                                                              .session
                                                              .durationLabel,
                                                          category:
                                                              'Meditation',
                                                          progress: 1.0,
                                                          description: b.session
                                                              .description,
                                                        ),
                                                      );
                                                    } else {
                                                      Navigator.of(context)
                                                          .pushNamed(
                                                        BookMeditationScreen
                                                            .routeName,
                                                        arguments: b.session,
                                                      );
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
                                                  ),
                                                  child: Text(
                                                    b.status ==
                                                            MeditationBookingStatus
                                                                .upcoming
                                                        ? 'Join session'
                                                        : (b.status ==
                                                                MeditationBookingStatus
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
                    label: 'Explore live meditation',
                    onPressed: () {
                      Navigator.of(context).pushReplacementNamed(
                        LiveMeditationScreen.routeName,
                      );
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
