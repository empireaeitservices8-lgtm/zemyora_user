import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora/features/doc/view_model/review_and_pay_view_model.dart';
import 'package:zemyora/widgets/app_custom_text_field.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';

/// UI screen for Review And Pay Screen in the Doctor Consultation & Booking feature.
class ReviewAndPayScreen extends StatefulWidget {
  static const routeName = '/ReviewAndPayScreen';

  final ReviewAndPayParams params;

  const ReviewAndPayScreen({
    super.key,
    required this.params,
  });

  @override
  State<ReviewAndPayScreen> createState() => _ReviewAndPayScreenState();
}

class _ReviewAndPayScreenState extends State<ReviewAndPayScreen> {
  late final ReviewAndPayViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = ReviewAndPayViewModel(params: widget.params);
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.transparent,
      ),
      child: ChangeNotifierProvider.value(
        value: _viewModel,
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: ZemyoraBackground(
            child: Consumer<ReviewAndPayViewModel>(
              builder: (context, vm, _) {
                final doctor = vm.params.doctor;

                return Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: EdgeInsets.fromLTRB(20.w, 30.spMin, 20.w, 24.h),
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
                                      color:
                                          Colors.white.withValues(alpha: 0.94),
                                      shape: const CircleBorder(),
                                      child: InkWell(
                                        onTap: () =>
                                            Navigator.maybePop(context),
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
                                    'Review & pay',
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

                            // Appointment summary card
                            Container(
                              width: double.infinity,
                              padding: EdgeInsets.all(16.w),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFAF9F4)
                                    .withValues(alpha: 0.88),
                                borderRadius: BorderRadius.circular(20.r),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.9),
                                  width: 1.1,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Appointment summary',
                                    style: TextStyle(
                                      fontSize: 14.sp,
                                      fontWeight: FontWeight.w700,
                                      color: ZemyoraColors.headingDark,
                                    ),
                                  ),
                                  SizedBox(height: 12.h),
                                  Row(
                                    children: [
                                      ClipOval(
                                        child: doctor.hasNetworkImage
                                            ? Image.network(
                                                doctor.imageUrl,
                                                width: 50.w,
                                                height: 50.w,
                                                fit: BoxFit.cover,
                                                alignment: Alignment.topCenter,
                                                errorBuilder: (_, __, ___) =>
                                                    _DoctorCircleFallback(),
                                              )
                                            : _DoctorCircleFallback(),
                                      ),
                                      SizedBox(width: 12.w),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              doctor.name,
                                              style: TextStyle(
                                                fontSize: 14.5.sp,
                                                fontWeight: FontWeight.w700,
                                                color:
                                                    ZemyoraColors.headingDark,
                                              ),
                                            ),
                                            SizedBox(height: 2.h),
                                            Text(
                                              vm.consultationTypeLabel,
                                              style: TextStyle(
                                                fontSize: 12.sp,
                                                color: ZemyoraColors.mutedText,
                                              ),
                                            ),
                                            SizedBox(height: 2.h),
                                            Text(
                                              vm.dateTimeLabel,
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
                                  SizedBox(height: 12.h),
                                  Text(
                                    'Patient: ${vm.params.patient.name}',
                                    style: TextStyle(
                                      fontSize: 12.sp,
                                      fontWeight: FontWeight.w500,
                                      color: ZemyoraColors.bodyDark,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 20.h),

                            // Payment details
                            Text(
                              'Payment details',
                              style: TextStyle(
                                fontSize: 15.sp,
                                fontWeight: FontWeight.w700,
                                color: ZemyoraColors.headingDark,
                              ),
                            ),
                            SizedBox(height: 10.h),
                            Container(
                              width: double.infinity,
                              padding: EdgeInsets.all(16.w),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFAF9F4)
                                    .withValues(alpha: 0.88),
                                borderRadius: BorderRadius.circular(20.r),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.9),
                                  width: 1.1,
                                ),
                              ),
                              child: Column(
                                children: [
                                  _FeeRow(
                                    label: 'Consultation fee',
                                    value: '₹${vm.consultationFee}',
                                  ),
                                  SizedBox(height: 8.h),
                                  _FeeRow(
                                    label: 'Other fees',
                                    value: '₹${vm.otherFees}',
                                  ),
                                  if (vm.discountAmount > 0) ...[
                                    SizedBox(height: 8.h),
                                    _FeeRow(
                                      label: 'Coupon discount',
                                      value: '-₹${vm.discountAmount}',
                                      valueColor: ZemyoraColors.forestGreen,
                                    ),
                                  ],
                                  Padding(
                                    padding:
                                        EdgeInsets.symmetric(vertical: 12.h),
                                    child: Divider(
                                      color: ZemyoraColors.inactiveDot
                                          .withValues(alpha: 0.7),
                                      height: 1,
                                    ),
                                  ),
                                  _FeeRow(
                                    label: 'Total payable',
                                    value: '₹${vm.totalPayable}',
                                    isBold: true,
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 14.h),

                            // Coupon code bar
                            CustomTextField(
                              controller: vm.couponController,
                              hint: 'Enter coupon code',
                              padding: EdgeInsets.zero,
                              fillColor: Colors.white.withValues(alpha: 0.94),
                              enableRoundedBorder: true,
                              borderRadius: 16.r,
                              enabledBorderColor: const Color(0xFFE5E8DF),
                              borderColor: ZemyoraColors.forestGreen,
                              textStyle: TextStyle(
                                fontSize: 13.5.sp,
                                fontWeight: FontWeight.w500,
                                color: ZemyoraColors.headingDark,
                              ),
                              hintStyle: TextStyle(
                                fontSize: 13.sp,
                                color: ZemyoraColors.mutedText
                                    .withValues(alpha: 0.8),
                              ),
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 14.w,
                                vertical: 14.h,
                              ),
                              suffixWidgetWidth: 68.w,
                              onSuffixTap: vm.applyCoupon,
                              suffixWidget: Text(
                                'Apply',
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.w700,
                                  color: ZemyoraColors.forestGreen,
                                ),
                              ),
                            ),
                            if (vm.couponMessage != null) ...[
                              SizedBox(height: 6.h),
                              Text(
                                vm.couponMessage!,
                                style: TextStyle(
                                  fontSize: 11.5.sp,
                                  fontWeight: FontWeight.w500,
                                  color: vm.couponSuccess
                                      ? ZemyoraColors.forestGreen
                                      : const Color(0xFFC62828),
                                ),
                              ),
                            ],
                            SizedBox(height: 22.h),

                            // Payment method
                            Text(
                              'Payment method',
                              style: TextStyle(
                                fontSize: 15.sp,
                                fontWeight: FontWeight.w700,
                                color: ZemyoraColors.headingDark,
                              ),
                            ),
                            SizedBox(height: 10.h),
                            _PaymentMethodTile(
                              icon: Icons.call_outlined,
                              title: 'UPI',
                              subtitle: 'Pay using your UPI app',
                              isSelected: vm.paymentMethod == PaymentMethod.upi,
                              onTap: () =>
                                  vm.selectPaymentMethod(PaymentMethod.upi),
                            ),
                            SizedBox(height: 10.h),
                            _PaymentMethodTile(
                              icon: Icons.verified_user_outlined,
                              title: 'Debit / credit card',
                              subtitle: 'Pay with a card',
                              isSelected:
                                  vm.paymentMethod == PaymentMethod.card,
                              onTap: () =>
                                  vm.selectPaymentMethod(PaymentMethod.card),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Bottom Pay button
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        20.w,
                        8.h,
                        20.w,
                        bottomInset > 0 ? bottomInset + 12.h : 18.h,
                      ),
                      child: SizedBox(
                        width: double.infinity,
                        height: 54.h,
                        child: Material(
                          color: ZemyoraColors.forestGreen,
                          borderRadius: BorderRadius.circular(28.r),
                          child: InkWell(
                            onTap: vm.isBooking ? null : () => vm.onPay(context),
                            borderRadius: BorderRadius.circular(28.r),
                            child: Padding(
                              padding: EdgeInsets.symmetric(horizontal: 24.w),
                              child: vm.isBooking
                                  ? Center(
                                      child: SizedBox(
                                        width: 22.w,
                                        height: 22.w,
                                        child: const CircularProgressIndicator(
                                          strokeWidth: 2.4,
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                            Colors.white,
                                          ),
                                        ),
                                      ),
                                    )
                                  : Stack(
                                      alignment: Alignment.center,
                                      children: [
                                        Text(
                                          'Pay ₹${vm.totalPayable}',
                                          style: TextStyle(
                                            fontSize: 15.sp,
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
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _DoctorCircleFallback extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 50.w,
      height: 50.w,
      color: const Color(0xFFE2EAD5),
      alignment: Alignment.center,
      child: Icon(
        Icons.person_rounded,
        size: 26.sp,
        color: ZemyoraColors.forestGreen,
      ),
    );
  }
}

class _FeeRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isBold;
  final Color? valueColor;

  const _FeeRow({
    required this.label,
    required this.value,
    this.isBold = false,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isBold ? 13.5.sp : 12.5.sp,
            fontWeight: isBold ? FontWeight.w700 : FontWeight.w400,
            color: isBold ? ZemyoraColors.headingDark : ZemyoraColors.mutedText,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isBold ? 14.5.sp : 12.5.sp,
            fontWeight: FontWeight.w700,
            color: valueColor ?? ZemyoraColors.headingDark,
          ),
        ),
      ],
    );
  }
}

class _PaymentMethodTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool isSelected;
  final VoidCallback onTap;

  const _PaymentMethodTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        decoration: BoxDecoration(
          color: const Color(0xFFFAF9F4).withValues(alpha: 0.88),
          borderRadius: BorderRadius.circular(18.r),
          border: Border.all(
            color: isSelected
                ? ZemyoraColors.forestGreen.withValues(alpha: 0.45)
                : Colors.white.withValues(alpha: 0.9),
            width: 1.1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 20.sp,
              color: ZemyoraColors.headingDark,
            ),
            SizedBox(width: 14.w),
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
                      fontSize: 11.5.sp,
                      color: ZemyoraColors.mutedText,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 20.w,
              height: 20.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected
                      ? ZemyoraColors.forestGreen
                      : ZemyoraColors.inactiveDot,
                  width: 1.5,
                ),
              ),
              alignment: Alignment.center,
              child: isSelected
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
