import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/profile/model/profile_sub_models.dart';
import 'package:zemyora/features/profile/view/payment_details_screen.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

class PaymentHistoryScreen extends StatelessWidget {
  static const String routeName = '/payment-history';

  const PaymentHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ZemyoraBackground(
        child: SafeArea(
          child: Column(
            children: [
              const ZemyoraPageHeader(title: 'Payment history'),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 24.h),
                  children: [
                    const ZemyoraSectionTitle(title: 'Your transactions'),
                    SizedBox(height: 10.h),
                    ...PaymentTransactionItem.defaults.map(
                      (tx) => Padding(
                        padding: EdgeInsets.only(bottom: 10.h),
                        child: ZemyoraCard(
                          onTap: () {
                            Navigator.of(context).pushNamed(
                              PaymentDetailsScreen.routeName,
                              arguments: tx,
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
                                child: const Icon(
                                  Icons.receipt_outlined,
                                  color: ZemyoraColors.forestGreen,
                                ),
                              ),
                              SizedBox(width: 12.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      tx.title,
                                      style: TextStyle(
                                        fontSize: 14.5.sp,
                                        fontWeight: FontWeight.w700,
                                        color: ZemyoraColors.headingDark,
                                      ),
                                    ),
                                    Text(
                                      tx.date,
                                      style: TextStyle(
                                        fontSize: 12.sp,
                                        color: ZemyoraColors.mutedText,
                                      ),
                                    ),
                                    SizedBox(height: 4.h),
                                    ZemyoraStatusPill(label: tx.status),
                                  ],
                                ),
                              ),
                              Text(
                                '₹${tx.amountInr}',
                                style: TextStyle(
                                  fontSize: 14.5.sp,
                                  fontWeight: FontWeight.w800,
                                  color: ZemyoraColors.headingDark,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
