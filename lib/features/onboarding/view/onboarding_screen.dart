import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora/features/onboarding/view_model/onboarding_view_model.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';

/// UI screen for Onboarding Screen in the Onboarding feature.
class OnboardingScreen extends StatefulWidget {
  static const routeName = '/OnboardingScreen';

  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  late final OnboardingViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = OnboardingViewModel();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: ChangeNotifierProvider.value(
        value: _viewModel,
        child: Scaffold(
          body: ZemyoraBackground(
            child: SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 28.w),
                child: Column(
                  children: [
                    SizedBox(height: 30.spMin),
                    const Spacer(flex: 3),
                    ZemyoraLogoBadge(size: 168.w),
                    SizedBox(height: 16.h),
                    Text(
                      'Zemyora',
                      style: TextStyle(
                        fontSize: 42.sp,
                        fontWeight: FontWeight.w700,
                        color: ZemyoraColors.forestGreen,
                        letterSpacing: -0.6,
                        height: 1.1,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      'AYURVEDA WELLNESS RETREAT',
                      style: TextStyle(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w500,
                        color: ZemyoraColors.bodyDark,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const Spacer(flex: 2),
                    Text(
                      'Find balance.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 22.sp,
                        fontWeight: FontWeight.w700,
                        color: ZemyoraColors.headingDark,
                        height: 1.3,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      'Feel more like yourself.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w400,
                        color: ZemyoraColors.bodyDark,
                        height: 1.35,
                      ),
                    ),
                    const Spacer(flex: 2),
                    Consumer<OnboardingViewModel>(
                      builder: (context, vm, _) {
                        return Column(
                          children: [
                            _ContinueButton(
                              onPressed: () => vm.onContinue(context),
                            ),
                            SizedBox(height: 20.h),
                            _OnboardingStepBar(
                              activeIndex: 0,
                              totalSteps: vm.totalSteps,
                            ),
                          ],
                        );
                      },
                    ),
                    SizedBox(height: 26.h),
                    Text(
                      'Your space for holistic care',
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w400,
                        color: ZemyoraColors.mutedText,
                      ),
                    ),
                    SizedBox(height: 24.h),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ContinueButton extends StatelessWidget {
  final VoidCallback onPressed;

  const _ContinueButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 236.w,
      height: 54.h,
      child: Material(
        color: ZemyoraColors.forestGreen,
        borderRadius: BorderRadius.circular(18.r),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(18.r),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 22.w),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Text(
                  'Continue',
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                    letterSpacing: 0.2,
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
    );
  }
}

class _OnboardingStepBar extends StatelessWidget {
  final int activeIndex;
  final int totalSteps;

  const _OnboardingStepBar({
    required this.activeIndex,
    required this.totalSteps,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(totalSteps, (index) {
        final isActive = index == activeIndex;
        return Container(
          width: isActive ? 42.w : 28.w,
          height: 3.5.h,
          margin: EdgeInsets.symmetric(horizontal: 3.w),
          decoration: BoxDecoration(
            color: isActive
                ? ZemyoraColors.forestGreen
                : ZemyoraColors.inactiveDot,
            borderRadius: BorderRadius.circular(4.r),
          ),
        );
      }),
    );
  }
}
