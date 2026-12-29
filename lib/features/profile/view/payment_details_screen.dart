import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/profile/model/profile_sub_models.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

class PaymentDetailsScreen extends StatelessWidget {
  static const String routeName = '/payment-details';

  final PaymentTransactionItem transaction;

  const PaymentDetailsScreen({
    super.key,
    required this.transaction,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ZemyoraBackground(
        child: SafeArea(
          child: Column(
            children: [
              const ZemyoraPageHeader(title: 'Payment details'),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 24.h),
                  children: [
                    const Center(child: ZemyoraSuccessIconBadge()),
                    SizedBox(height: 14.h),
                    Center(
                      child: Text(
                        '₹${transaction.amountInr}',
                        style: TextStyle(
                          fontSize: 28.sp,
                          fontWeight: FontWeight.w800,
                          color: ZemyoraColors.headingDark,
                        ),
                      ),
                    ),
                    Center(
                      child: Text(
                        'Payment ${transaction.status.toLowerCase()}',
                        style: TextStyle(
                          fontSize: 13.sp,
                          color: ZemyoraColors.mutedText,
                        ),
                      ),
                    ),
                    SizedBox(height: 20.h),
                    ZemyoraCard(
                      child: Column(
                        children: [
                          ZemyoraInfoRow(
                            label: 'Session',
                            value: transaction.title,
                          ),
                          ZemyoraInfoRow(
                            label: 'Transaction ID',
                            value: transaction.id,
                          ),
                          ZemyoraInfoRow(
                            label: 'Date',
                            value: transaction.date,
                          ),
                          ZemyoraInfoRow(
                            label: 'Payment method',
                            value: transaction.method,
                          ),
                          ZemyoraInfoRow(
                            label: 'Amount paid',
                            value: '₹${transaction.amountInr}',
                          ),
                          ZemyoraInfoRow(
                            label: 'Status',
                            value: transaction.status,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 20.h),
                child: ZemyoraPrimaryButton(
                  label: 'Download receipt',
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Receipt downloaded')),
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
