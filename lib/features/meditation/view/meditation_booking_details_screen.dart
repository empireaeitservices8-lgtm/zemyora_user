import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/meditation/model/meditation_models.dart';
import 'package:zemyora/features/meditation/repo/meditation_repo.dart';
import 'package:zemyora/features/meditation/view/join_live_meditation_screen.dart';
import 'package:zemyora/features/meditation/view/meditation_booking_cancelled_screen.dart';
import 'package:zemyora/utils/api_helper.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_loader.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

/// UI screen for Meditation Booking Details Screen in the Meditation feature.
/// Uses APIs: GET /api/v1/yoga/bookings/{id}/, POST /api/v1/yoga/bookings/{id}/cancel/.
class MeditationBookingDetailsScreen extends StatefulWidget {
  static const String routeName = '/meditation-booking-details';

  final MeditationBookingItem booking;

  const MeditationBookingDetailsScreen({
    super.key,
    required this.booking,
  });

  @override
  State<MeditationBookingDetailsScreen> createState() =>
      _MeditationBookingDetailsScreenState();
}

class _MeditationBookingDetailsScreenState
    extends State<MeditationBookingDetailsScreen> {
  final MeditationRepo _repo = MeditationRepo();
  late MeditationBookingItem _booking;
  bool _isLoading = false;
  bool _isCancelling = false;

  MeditationBookingItem get booking => _booking;

  @override
  void initState() {
    super.initState();
    _booking = widget.booking;
    _loadDetail();
  }

  /// Fetches latest meditation booking details via GET /api/v1/yoga/bookings/{id}/.
  Future<void> _loadDetail() async {
    final id = _booking.apiId.isNotEmpty ? _booking.apiId : _booking.bookingId;
    if (int.tryParse(id) == null) return;

    setState(() => _isLoading = true);
    try {
      final fresh = await _repo.getMeditationBookingDetail(id);
      if (!mounted) return;
      setState(() => _booking = fresh);
    } catch (_) {
      // Keep the passed booking item if refresh fails.
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  /// Cancels the booking via POST /api/v1/yoga/bookings/{id}/cancel/.
  Future<void> _confirmCancel() async {
    if (_isCancelling) return;
    final id = _booking.apiId.isNotEmpty ? _booking.apiId : _booking.bookingId;

    setState(() => _isCancelling = true);
    try {
      final res = await _repo.cancelMeditationBooking(id);
      if (!mounted) return;
      final updatedBooking = MeditationBookingItem(
        apiId: booking.apiId,
        bookingId: (res['booking_code'] ?? booking.bookingId).toString(),
        session: booking.session,
        sessionType: booking.sessionType,
        participant: booking.participant,
        patientProfileId: booking.patientProfileId,
        status: MeditationBookingStatus.cancelled,
        amountPaidInr: booking.amountPaidInr,
        formattedAmountPaid: booking.formattedAmountPaid,
        paymentStatusLabel:
            (res['payment_status_label'] ?? 'Refunded').toString(),
      );
      Navigator.of(context).pushReplacementNamed(
        MeditationBookingCancelledScreen.routeName,
        arguments: updatedBooking,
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
            content: Text(
              msg,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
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
                'Cancel this session?',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w800,
                  color: ZemyoraColors.headingDark,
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
    final amountPaid = booking.formattedAmountPaid.isNotEmpty
        ? booking.formattedAmountPaid
        : '₹${booking.amountPaidInr > 0 ? booking.amountPaidInr : booking.session.feeInr}';
    final statusLabel = switch (booking.status) {
      MeditationBookingStatus.upcoming => 'Confirmed',
      MeditationBookingStatus.completed => 'Completed',
      MeditationBookingStatus.cancelled => 'Cancelled',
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
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              booking.session.title,
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w800,
                                color: ZemyoraColors.headingDark,
                              ),
                            ),
                            Text(
                              '${booking.session.instructor} • ${booking.session.durationLabel}',
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: ZemyoraColors.mutedText,
                              ),
                            ),
                            SizedBox(height: 8.h),
                            ZemyoraStatusPill(label: statusLabel),
                          ],
                        ),
                      ),
                      SizedBox(height: 16.h),
                      const ZemyoraSectionTitle(title: 'Session information'),
                      SizedBox(height: 8.h),
                      ZemyoraCard(
                        child: Column(
                          children: [
                            ZemyoraInfoRow(
                              label: 'Schedule',
                              value:
                                  '${booking.session.dateLabel} • ${booking.session.timeLabel}',
                            ),
                            ZemyoraInfoRow(
                              label: 'Participant',
                              value: booking.participant,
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
                              value: amountPaid,
                            ),
                            ZemyoraInfoRow(
                              label: 'Payment status',
                              value: booking.paymentStatusLabel,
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
                        label: 'Join session',
                        onPressed: () {
                          Navigator.of(context).pushNamed(
                            JoinLiveMeditationScreen.routeName,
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
