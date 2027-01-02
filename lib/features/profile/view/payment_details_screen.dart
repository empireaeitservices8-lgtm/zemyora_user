import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/profile/model/profile_sub_models.dart';
import 'package:zemyora/features/profile/repo/profile_repo.dart';
import 'package:zemyora/utils/api_helper.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_loader.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

/// UI screen for Payment Details Screen in the Profile & Account Settings feature.
/// Uses APIs: GET /api/v1/payments/{id}/.
class PaymentDetailsScreen extends StatefulWidget {
  static const String routeName = '/payment-details';

  final PaymentTransactionItem transaction;

  const PaymentDetailsScreen({
    super.key,
    required this.transaction,
  });

  @override
  State<PaymentDetailsScreen> createState() => _PaymentDetailsScreenState();
}

class _PaymentDetailsScreenState extends State<PaymentDetailsScreen> {
  final ProfileRepo _repo = ProfileRepo();
  late PaymentTransactionItem _transaction;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _transaction = widget.transaction;
    if (_transaction.paymentId.isNotEmpty) {
      _loadDetail();
    }
  }

  /// Handles loadDetail by calling GET /api/v1/payments/{id}/.
  Future<void> _loadDetail() async {
    if (_transaction.paymentId.isEmpty) return;
    setState(() => _isLoading = true);
    try {
      final fetched = await _repo.getPaymentDetail(_transaction.paymentId);
      if (!mounted) return;
      setState(() => _transaction = fetched);
    } catch (e) {
      if (!mounted) return;
      final msg = ApiHelper.extractError(
        e,
        fallback: 'Unable to load payment details.',
      );
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(duration: const Duration(seconds: 1), 
            backgroundColor: const Color(0xFF9E2A2B),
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
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final transaction = _transaction;

    return Scaffold(
      body: ZemyoraLoadingOverlay(
        isLoading: _isLoading,
        child: ZemyoraBackground(
          child: SafeArea(
            child: Column(
              children: [
                const ZemyoraPageHeader(title: 'Payment details'),
                Expanded(
                  child: RefreshIndicator(
                    color: ZemyoraColors.forestGreen,
                    onRefresh: _loadDetail,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 24.h),
                      children: [
                        const Center(child: ZemyoraSuccessIconBadge()),
                        SizedBox(height: 14.h),
                        Center(
                          child: Text(
                            transaction.displayAmount,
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
                                value: transaction.displayAmount,
                              ),
                              if (transaction.status == 'Refunded' &&
                                  transaction.refundAmountInr.isNotEmpty)
                                ZemyoraInfoRow(
                                  label: 'Refunded amount',
                                  value:
                                      '₹${transaction.refundAmountInr.replaceAll('.00', '')}',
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
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 20.h),
                  child: ZemyoraPrimaryButton(
                    label: 'Download receipt',
                    onPressed: () {
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          const SnackBar(duration: const Duration(seconds: 1), 
                            backgroundColor: Color(0xFF233B2C),
                            content: Text(
                              'Receipt downloaded',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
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
