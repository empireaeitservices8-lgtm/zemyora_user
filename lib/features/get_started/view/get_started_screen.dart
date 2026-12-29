import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora/features/get_started/view_model/get_started_view_model.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';

/// UI screen for Get Started Screen in the Get Started feature.
class GetStartedScreen extends StatefulWidget {
  static const routeName = '/GetStartedScreen';

  const GetStartedScreen({super.key});

  @override
  State<GetStartedScreen> createState() => _GetStartedScreenState();
}

class _GetStartedScreenState extends State<GetStartedScreen> {
  late final GetStartedViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = GetStartedViewModel();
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
        systemNavigationBarColor: Colors.transparent,
      ),
      child: ChangeNotifierProvider.value(
        value: _viewModel,
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: ZemyoraBackground(
            child: SafeArea(
              top: false,
              child: Consumer<GetStartedViewModel>(
                builder: (context, vm, _) {
                  final activeSlide = vm.slides[vm.currentIndex];
                  return Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 30.spMin),
                        // Top Brand Header
                        Padding(
                          padding: EdgeInsets.only(left: 10.w),
                          child: Row(
                            children: [
                              ZemyoraLogoMark(size: 30.w),
                              SizedBox(width: 8.w),
                              Text(
                                'Zemyora',
                                style: TextStyle(
                                  fontSize: 19.sp,
                                  fontWeight: FontWeight.w700,
                                  color: ZemyoraColors.forestGreen,
                                  letterSpacing: -0.3,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 18.h),
                        // Hero Photo Card
                        Expanded(
                          child: SizedBox(
                            width: double.infinity,
                            child: PageView.builder(
                              controller: vm.pageController,
                              itemCount: vm.slides.length,
                              onPageChanged: vm.onPageChanged,
                              itemBuilder: (context, index) {
                                final slide = vm.slides[index];
                                return _HeroImageCard(
                                  imageAsset: slide.imageAsset,
                                  badgeLabel: slide.badgeLabel,
                                );
                              },
                            ),
                          ),
                        ),
                        SizedBox(height: 20.h),
                        // Title & Subtitle
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 250),
                          layoutBuilder: (currentChild, previousChildren) {
                            return Stack(
                              alignment: Alignment.centerLeft,
                              children: [
                                ...previousChildren,
                                if (currentChild != null) currentChild,
                              ],
                            );
                          },
                          child: Column(
                            key: ValueKey<int>(vm.currentIndex),
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                activeSlide.title,
                                style: TextStyle(
                                  fontSize: 32.sp,
                                  fontWeight: FontWeight.w800,
                                  color: ZemyoraColors.headingDark,
                                  height: 1.15,
                                  letterSpacing: -0.6,
                                ),
                              ),
                              SizedBox(height: 10.h),
                              Text(
                                activeSlide.subtitle,
                                style: TextStyle(
                                  fontSize: 13.5.sp,
                                  fontWeight: FontWeight.w400,
                                  color: ZemyoraColors.mutedText,
                                  height: 1.45,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 20.h),
                        // 3-Dot Indicator
                        Row(
                          children: List.generate(vm.slides.length, (index) {
                            final isActive = index == vm.currentIndex;
                            return AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              curve: Curves.easeOut,
                              width: isActive ? 28.w : 6.w,
                              height: 6.h,
                              margin: EdgeInsets.only(right: 6.w),
                              decoration: BoxDecoration(
                                color: isActive
                                    ? ZemyoraColors.forestGreen
                                    : ZemyoraColors.inactiveDot,
                                borderRadius: BorderRadius.circular(6.r),
                              ),
                            );
                          }),
                        ),
                        SizedBox(height: 28.h),
                        // Full-width "Get started" Pill CTA
                        SizedBox(
                          width: double.infinity,
                          height: 54.h,
                          child: Material(
                            color: ZemyoraColors.forestGreen,
                            borderRadius: BorderRadius.circular(28.r),
                            child: InkWell(
                              onTap: () => vm.onGetStarted(context),
                              borderRadius: BorderRadius.circular(28.r),
                              child: Padding(
                                padding: EdgeInsets.symmetric(horizontal: 24.w),
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    Text(
                                      'Get started',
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
                        ),
                        SizedBox(height: 18.h),
                        // Already a member? Sign in
                        Center(
                          child: GestureDetector(
                            onTap: () => vm.onSignIn(context),
                            behavior: HitTestBehavior.opaque,
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 12.w,
                                vertical: 6.h,
                              ),
                              child: Text(
                                'Already a member? Sign in',
                                style: TextStyle(
                                  fontSize: 13.5.sp,
                                  fontWeight: FontWeight.w600,
                                  color: ZemyoraColors.forestGreen,
                                ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: 16.h),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroImageCard extends StatelessWidget {
  final String imageAsset;
  final String badgeLabel;

  const _HeroImageCard({
    required this.imageAsset,
    required this.badgeLabel,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(28.r),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            imageAsset,
            fit: BoxFit.cover,
          ),
          // Top-left "Holistic care" pill badge
          Positioned(
            top: 14.h,
            left: 14.w,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 7.h),
              decoration: BoxDecoration(
                color: ZemyoraColors.creamBadge.withValues(alpha: 0.94),
                borderRadius: BorderRadius.circular(20.r),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.eco_outlined,
                    size: 15.sp,
                    color: ZemyoraColors.forestGreen,
                  ),
                  SizedBox(width: 6.w),
                  Text(
                    badgeLabel,
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w500,
                      color: ZemyoraColors.headingDark,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
