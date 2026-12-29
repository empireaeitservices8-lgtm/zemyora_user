import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/profile/view/membership_payment_success_screen.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

class ReviewMembershipScreen extends StatefulWidget {
  static const String routeName = '/review-membership';

  final String planName;

  const ReviewMembershipScreen({
    super.key,
    this.planName = 'Monthly',
  });

  @override
  State<ReviewMembershipScreen> createState() => _ReviewMembershipScreenState();
}

class _ReviewMembershipScreenState extends State<ReviewMembershipScreen> {
  String _paymentMethod = 'UPI';

  @override
  Widget build(BuildContext context) {
    final isMonthly = widget.planName == 'Monthly';
    final amount = isMonthly ? '₹499' : '₹4,999';

    return Scaffold(
      body: ZemyoraBackground(
        child: SafeArea(
          child: Column(
            children: [
              const ZemyoraPageHeader(title: 'Review membership'),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 24.h),
                  children: [
                    const ZemyoraSectionTitle(title: 'Plan summary'),
                    SizedBox(height: 8.h),
                    ZemyoraCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isMonthly
                                ? 'Monthly membership'
                                : 'Yearly membership',
                            style: TextStyle(
                              fontSize: 15.5.sp,
                              fontWeight: FontWeight.w800,
                              color: ZemyoraColors.headingDark,
                            ),
                          ),
                          const Divider(color: Color(0xFFE3E8DC)),
                          ZemyoraInfoRow(
                            label: 'Total payable',
                            value: amount,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 16.h),
                    const ZemyoraSectionTitle(title: 'Payment method'),
                    SizedBox(height: 8.h),
                    ...['UPI', 'Debit / credit card'].map(
                      (m) => Padding(
                        padding: EdgeInsets.only(bottom: 8.h),
                        child: ZemyoraCard(
                          onTap: () => setState(() => _paymentMethod = m),
                          child: Row(
                            children: [
                              Icon(
                                m == 'UPI'
                                    ? Icons.account_balance_wallet_outlined
                                    : Icons.credit_card_rounded,
                                color: ZemyoraColors.forestGreen,
                              ),
                              SizedBox(width: 12.w),
                              Expanded(child: Text(m)),
                              Radio<String>(
                                value: m,
                                groupValue: _paymentMethod,
                                activeColor: ZemyoraColors.forestGreen,
                                onChanged: (v) {
                                  if (v != null) {
                                    setState(() => _paymentMethod = v);
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 12.h),
                    const ZemyoraCard(
                      child: Text(
                        'Billing information: Access is valid for the selected period and renews unless cancelled.',
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 20.h),
                child: ZemyoraPrimaryButton(
                  label: 'Pay $amount',
                  onPressed: () {
                    Navigator.of(context).pushReplacementNamed(
                      MembershipPaymentSuccessScreen.routeName,
                      arguments: widget.planName,
                    );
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
