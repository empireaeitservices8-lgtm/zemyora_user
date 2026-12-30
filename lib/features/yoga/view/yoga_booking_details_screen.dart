import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/yoga/model/yoga_booking_models.dart';
import 'package:zemyora/features/yoga/repo/yoga_repo.dart';
import 'package:zemyora/features/yoga/view/join_live_yoga_screen.dart';
import 'package:zemyora/features/yoga/view/yoga_booking_cancelled_screen.dart';
import 'package:zemyora/utils/api_helper.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_loader.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

/// UI screen for Yoga Booking Details Screen in the Yoga feature.
/// Uses APIs: GET /api/v1/yoga/bookings/{id}/, POST /api/v1/yoga/bookings/{id}/cancel/.
class YogaBookingDetailsScreen extends StatefulWidget {
  static const String routeName = '/yoga-booking-details';

  final YogaBookingItem booking;

  const YogaBookingDetailsScreen({
    super.key,
    required this.booking,
  });

  @override
  State<YogaBookingDetailsScreen> createState() =>
      _YogaBookingDetailsScreenState();
}

class _YogaBookingDetailsScreenState extends State<YogaBookingDetailsScreen> {
  final YogaRepo _repo = YogaRepo();
  late YogaBookingItem _booking;
  bool _isLoading = false;
  bool _isCancelling = false;

  YogaBookingItem get booking => _booking;

  @override
  void initState() {
    super.initState();
    _booking = widget.booking;
    _loadBookingDetail();
  }

  /// Fetches the latest booking details via GET /api/v1/yoga/bookings/{id}/.
  Future<void> _loadBookingDetail() async {
    final id = _booking.apiId.isNotEmpty ? _booking.apiId : _booking.bookingId;
    if (int.tryParse(id) == null) return;

    setState(() => _isLoading = true);
    try {
      final fresh = await _repo.getYogaBookingDetail(id);
      if (!mounted) return;
      setState(() => _booking = fresh);
    } catch (_) {
      // Keep the passed booking item if the refresh fails.
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  /// Cancels the booking via POST /api/v1/yoga/bookings/{id}/cancel/.
  Future<void> _confirmCancel() async {
    if (_isCancelling) return;
    final id = booking.apiId.isNotEmpty ? booking.apiId : booking.bookingId;

    setState(() => _isCancelling = true);
    try {
      await _repo.cancelYogaBooking(id);
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed(
        YogaBookingCancelledScreen.routeName,
        arguments: booking,
      );
    } catch (e) {
      if (!mounted) return;
      final msg = ApiHelper.extractError(
        e,
        fallback: 'Unable to cancel booking.',
      );
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFF9E2A2B),
            duration: const Duration(seconds: 3),
            content: Row(
              children: [
                const Icon(
                  Icons.error_outline_rounded,
                  color: Colors.white,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    msg,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
    } finally {
      if (mounted) setState(() => _isCancelling = false);
    }
  }

  void _showCancelSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFFFAF9F4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20.w,
            20.h,
            20.w,
            MediaQuery.of(sheetContext).padding.bottom + 20.h,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const ZemyoraSuccessIconBadge(
                icon: Icons.priority_high_rounded,
                iconColor: Color(0xFF9E3B3B),
                size: 64,
              ),
              SizedBox(height: 12.h),
              Text(
                'Cancel this class?',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w800,
                  color: ZemyoraColors.headingDark,
                ),
              ),
              SizedBox(height: 6.h),
              Text(
                '${booking.yogaClass.title} • ${booking.yogaClass.dateLabel}',
                style: TextStyle(
                  fontSize: 13.sp,
                  color: ZemyoraColors.mutedText,
                ),
              ),
              SizedBox(height: 18.h),
              ZemyoraDestructiveButton(
                label: 'Confirm cancellation',
                onPressed: () {
                  Navigator.pop(sheetContext);
                  _confirmCancel();
                },
              ),
              SizedBox(height: 10.h),
              ZemyoraOutlinedButton(
                label: 'Keep booking',
                onPressed: () => Navigator.pop(sheetContext),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final statusLabel = switch (booking.status) {
      YogaBookingStatus.upcoming => 'Confirmed',
      YogaBookingStatus.completed => 'Completed',
      YogaBookingStatus.cancelled => 'Cancelled',
    };

    return Scaffold(
      body: ZemyoraLoadingOverlay(
        isLoading: _isLoading || _isCancelling,
        child: ZemyoraBackground(
        child: SafeArea(
          child: Column(
            children: [
              const ZemyoraPageHeader(title: 'My booking'),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 24.h),
                  children: [
                    ZemyoraCard(
                      child: Row(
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
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  booking.yogaClass.title,
                                  style: TextStyle(
                                    fontSize: 15.5.sp,
                                    fontWeight: FontWeight.w800,
                                    color: ZemyoraColors.headingDark,
                                  ),
                                ),
                                Text(
                                  '${booking.yogaClass.instructor} • ${booking.yogaClass.durationLabel}',
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    color: ZemyoraColors.mutedText,
                                  ),
                                ),
                                SizedBox(height: 4.h),
                                ZemyoraStatusPill(label: statusLabel),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 16.h),
                    const ZemyoraSectionTitle(title: 'Class information'),
                    SizedBox(height: 8.h),
                    ZemyoraCard(
                      child: Column(
                        children: [
                          ZemyoraInfoRow(
                            label: 'Schedule',
                            value:
                                '${booking.yogaClass.dateLabel} • ${booking.yogaClass.timeLabel}',
                          ),
                          ZemyoraInfoRow(
                            label: 'Participant',
                            value: booking.participant,
                          ),
                          ZemyoraInfoRow(
                            label: 'Session type',
                            value: booking.sessionType,
                          ),
                          ZemyoraInfoRow(
                            label: 'Booking ID',
                            value: booking.bookingId,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 16.h),
                    const ZemyoraSectionTitle(title: 'Payment information'),
                    SizedBox(height: 8.h),
                    ZemyoraCard(
                      child: Column(
                        children: [
                          ZemyoraInfoRow(
                            label: 'Amount paid',
                            value: '₹${booking.yogaClass.feeInr}',
                          ),
                          const ZemyoraInfoRow(
                            label: 'Payment status',
                            value: 'Paid',
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 20.h),
                child: Column(
                  children: [
                    ZemyoraPrimaryButton(
                      label: 'Join class',
                      onPressed: () {
                        Navigator.of(context).pushNamed(
                          JoinLiveYogaScreen.routeName,
                          arguments: booking,
                        );
                      },
                    ),
                    SizedBox(height: 10.h),
                    ZemyoraOutlinedButton(
                      label: 'Cancel booking',
                      textColor: const Color(0xFF9E3B3B),
                      onPressed: () => _showCancelSheet(context),
                    ),
                  ],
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
