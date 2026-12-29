import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/profile/model/membership_model.dart';
import 'package:zemyora/features/profile/repo/profile_repo.dart';
import 'package:zemyora/features/profile/view/membership_payment_success_screen.dart';
import 'package:zemyora/utils/api_helper.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_loader.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';

/// UI screen for Review Membership Screen in the Profile & Account Settings feature.
/// Uses APIs: POST /api/v1/memberships/subscribe/.
class ReviewMembershipScreen extends StatefulWidget {
  static const String routeName = '/review-membership';

  final String planName;
  final MembershipPlanModel? plan;

  const ReviewMembershipScreen({
    super.key,
    this.planName = 'Monthly',
    this.plan,
  });

  @override
  State<ReviewMembershipScreen> createState() => _ReviewMembershipScreenState();
}

class _ReviewMembershipScreenState extends State<ReviewMembershipScreen> {
  final ProfileRepo _repo = ProfileRepo();
  String _paymentMethod = 'UPI';
  bool _isSubmitting = false;

  /// Handles subscribe by calling POST /api/v1/memberships/subscribe/.
  Future<void> _subscribe() async {
    if (_isSubmitting) return;
    final planId = widget.plan?.id ?? (widget.planName == 'Monthly' ? 1 : 2);
    final apiMethod = _paymentMethod.toUpperCase() == 'UPI' ? 'UPI' : 'CARD';

    setState(() => _isSubmitting = true);
    try {
      final result = await _repo.subscribeMembership(
        planId: planId,
        paymentMethod: apiMethod,
      );
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed(
        MembershipPaymentSuccessScreen.routeName,
        arguments: result,
      );
    } catch (e) {
      if (!mounted) return;
      final msg = ApiHelper.extractError(
        e,
        fallback: 'Unable to complete membership payment.',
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
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    final isMonthly =
        widget.plan != null ? !widget.plan!.isYearly : widget.planName == 'Monthly';
    final planTitle = widget.plan?.name ??
        (isMonthly ? 'Monthly membership' : 'Yearly membership');
    final accessPeriod = widget.plan?.accessPeriodLabel ??
        (isMonthly ? 'One month of access' : 'One year of access');
    final amount = widget.plan?.formattedPrice ?? (isMonthly ? '₹499' : '₹4,999');

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: ZemyoraLoadingOverlay(
          isLoading: _isSubmitting,
          child: ZemyoraBackground(
          child: SafeArea(
            top: false,
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(20.w, 30.spMin, 20.w, 20.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Top bar
                        SizedBox(
                          height: 42.h,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Material(
                                  color: Colors.white.withValues(alpha: 0.94),
                                  shape: const CircleBorder(),
                                  child: InkWell(
                                    onTap: () => Navigator.maybePop(context),
                                    customBorder: const CircleBorder(),
                                    child: SizedBox(
                                      width: 40.w,
                                      height: 40.w,
                                      child: Icon(
                                        Icons.arrow_back_rounded,
                                        size: 20.sp,
                                        color: ZemyoraColors.headingDark,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              Text(
                                'Review membership',
                                style: TextStyle(
                                  fontSize: 17.sp,
                                  fontWeight: FontWeight.w700,
                                  color: ZemyoraColors.headingDark,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 18.h),

                        // Plan summary
                        Text(
                          'Plan summary',
                          style: TextStyle(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w800,
                            color: ZemyoraColors.headingDark,
                          ),
                        ),
                        SizedBox(height: 12.h),
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(18.w),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFAF9F4)
                                .withValues(alpha: 0.90),
                            borderRadius: BorderRadius.circular(22.r),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.92),
                              width: 1.1,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: EdgeInsets.only(top: 1.h),
                                    child: Icon(
                                      Icons.auto_awesome_outlined,
                                      size: 22.sp,
                                      color: ZemyoraColors.forestGreen,
                                    ),
                                  ),
                                  SizedBox(width: 14.w),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          planTitle,
                                          style: TextStyle(
                                            fontSize: 15.sp,
                                            fontWeight: FontWeight.w800,
                                            color: ZemyoraColors.headingDark,
                                          ),
                                        ),
                                        SizedBox(height: 4.h),
                                        Text(
                                          accessPeriod,
                                          style: TextStyle(
                                            fontSize: 11.5.sp,
                                            color: ZemyoraColors.mutedText,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              Padding(
                                padding: EdgeInsets.symmetric(vertical: 16.h),
                                child: Divider(
                                  color: ZemyoraColors.inactiveDot
                                      .withValues(alpha: 0.55),
                                  height: 1,
                                ),
                              ),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Total payable',
                                    style: TextStyle(
                                      fontSize: 12.sp,
                                      color: ZemyoraColors.mutedText,
                                    ),
                                  ),
                                  Text(
                                    amount,
                                    style: TextStyle(
                                      fontSize: 13.5.sp,
                                      fontWeight: FontWeight.w800,
                                      color: ZemyoraColors.headingDark,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 22.h),

                        // Payment method
                        Text(
                          'Payment method',
                          style: TextStyle(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w800,
                            color: ZemyoraColors.headingDark,
                          ),
                        ),
                        SizedBox(height: 12.h),
                        _PaymentMethodCard(
                          icon: Icons.phone_android_rounded,
                          title: 'UPI',
                          subtitle: 'Pay using your UPI app',
                          selected: _paymentMethod == 'UPI',
                          onTap: () => setState(() => _paymentMethod = 'UPI'),
                        ),
                        SizedBox(height: 10.h),
                        _PaymentMethodCard(
                          icon: Icons.credit_card_outlined,
                          title: 'Debit / credit card',
                          subtitle: 'Secure card payment',
                          selected: _paymentMethod == 'Debit / credit card',
                          onTap: () => setState(
                            () => _paymentMethod = 'Debit / credit card',
                          ),
                        ),
                        SizedBox(height: 18.h),

                        // Billing information card
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(18.w),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFAF9F4)
                                .withValues(alpha: 0.90),
                            borderRadius: BorderRadius.circular(22.r),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.92),
                              width: 1.1,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Billing information',
                                style: TextStyle(
                                  fontSize: 13.5.sp,
                                  fontWeight: FontWeight.w700,
                                  color: ZemyoraColors.headingDark,
                                ),
                              ),
                              SizedBox(height: 10.h),
                              Text(
                                'Access is valid for the selected period.',
                                style: TextStyle(
                                  fontSize: 11.5.sp,
                                  color: ZemyoraColors.mutedText,
                                ),
                              ),
                              SizedBox(height: 6.h),
                              Text(
                                'Final renewal terms shown before payment.',
                                style: TextStyle(
                                  fontSize: 11.5.sp,
                                  color: ZemyoraColors.mutedText,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Pay CTA
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    20.w,
                    8.h,
                    20.w,
                    bottomInset > 0 ? 12.h : 20.h,
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    height: 54.h,
                    child: Material(
                      color: ZemyoraColors.forestGreen,
                      borderRadius: BorderRadius.circular(28.r),
                      child: InkWell(
                        onTap: _isSubmitting ? null : _subscribe,
                        borderRadius: BorderRadius.circular(28.r),
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 24.w),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Text(
                                _isSubmitting ? 'Processing...' : 'Pay $amount',
                                style: TextStyle(
                                  fontSize: 14.5.sp,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                              Align(
                                alignment: Alignment.centerRight,
                                child: Icon(
                                  Icons.arrow_forward_rounded,
                                  color: Colors.white,
                                  size: 20.sp,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        ),
      ),
    );
  }
}

class _PaymentMethodCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  const _PaymentMethodCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        width: double.infinity,
        padding: EdgeInsets.all(14.w),
        decoration: BoxDecoration(
          color: const Color(0xFFFAF9F4).withValues(alpha: 0.90),
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(
            color: selected
                ? ZemyoraColors.forestGreen.withValues(alpha: 0.55)
                : Colors.white.withValues(alpha: 0.92),
            width: selected ? 1.2 : 1.1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 40.w,
              height: 40.w,
              decoration: BoxDecoration(
                color: const Color(0xFFE2ECD6),
                borderRadius: BorderRadius.circular(12.r),
              ),
              alignment: Alignment.center,
              child: Icon(
                icon,
                size: 20.sp,
                color: ZemyoraColors.forestGreen,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 13.5.sp,
                      fontWeight: FontWeight.w700,
                      color: ZemyoraColors.headingDark,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: ZemyoraColors.mutedText,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 22.w,
              height: 22.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                border: Border.all(
                  color: selected
                      ? ZemyoraColors.forestGreen
                      : const Color(0xFFD5DCD0),
                  width: 1.5,
                ),
              ),
              alignment: Alignment.center,
              child: selected
                  ? Container(
                      width: 10.w,
                      height: 10.w,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: ZemyoraColors.forestGreen,
                      ),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
