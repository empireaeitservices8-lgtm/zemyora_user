import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

class LogWeightScreen extends StatefulWidget {
  static const String routeName = '/log-weight';

  const LogWeightScreen({super.key});

  @override
  State<LogWeightScreen> createState() => _LogWeightScreenState();
}

class _LogWeightScreenState extends State<LogWeightScreen> {
  final TextEditingController _weightController =
      TextEditingController(text: '62.1');
  final String _dateLabel = '23 December 2026';

  @override
  void dispose() {
    _weightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ZemyoraBackground(
        child: SafeArea(
          child: Column(
            children: [
              const ZemyoraPageHeader(title: 'Log weight'),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 24.h),
                  children: [
                    const Center(
                      child: ZemyoraSuccessIconBadge(
                        icon: Icons.monitor_weight_outlined,
                      ),
                    ),
                    SizedBox(height: 14.h),
                    Center(
                      child: Text(
                        'Add a weight entry',
                        style: TextStyle(
                          fontSize: 20.sp,
                          fontWeight: FontWeight.w800,
                          color: ZemyoraColors.headingDark,
                        ),
                      ),
                    ),
                    SizedBox(height: 20.h),
                    const ZemyoraSectionTitle(title: 'Weight (kg)'),
                    SizedBox(height: 8.h),
                    TextField(
                      controller: _weightController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        suffixText: 'kg',
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16.r),
                        ),
                      ),
                    ),
                    SizedBox(height: 14.h),
                    const ZemyoraSectionTitle(title: 'Date'),
                    SizedBox(height: 8.h),
                    ZemyoraCard(
                      child: Row(
                        children: [
                          const Icon(
                            Icons.calendar_today_rounded,
                            color: ZemyoraColors.forestGreen,
                            size: 18,
                          ),
                          SizedBox(width: 10.w),
                          Text(
                            _dateLabel,
                            style: TextStyle(
                              fontSize: 13.5.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 14.h),
                    const ZemyoraCard(
                      child: Row(
                        children: [
                          Icon(
                            Icons.lock_outline_rounded,
                            color: ZemyoraColors.forestGreen,
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Your weight is private and stored only in your wellness history.',
                            ),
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
                  label: 'Save entry',
                  onPressed: () {
                    final parsed =
                        double.tryParse(_weightController.text.trim()) ?? 62.1;
                    Navigator.of(context).pop(parsed);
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
