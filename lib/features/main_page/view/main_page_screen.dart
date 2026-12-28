import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:zemyora/features/doc/view/doc_screen.dart';
import 'package:zemyora/features/home/view/home_screen.dart';
import 'package:zemyora/features/main_page/view_model/main_page_view_model.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';

class MainPageScreen extends StatefulWidget {
  static const routeName = '/MainPageScreen';

  const MainPageScreen({super.key});

  @override
  State<MainPageScreen> createState() => _MainPageScreenState();
}

class _MainPageScreenState extends State<MainPageScreen> {
  late final MainPageViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = MainPageViewModel();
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
        child: Consumer<MainPageViewModel>(
          builder: (context, vm, _) {
            return Scaffold(
              backgroundColor: Colors.transparent,
              extendBody: true,
              body: IndexedStack(
                index: vm.currentIndex,
                children: [
                  HomeScreen(onSwitchTab: vm.setTab),
                  DocScreen(
                    onSwitchTab: vm.setTab,
                    isActive: vm.currentIndex == 1,
                  ),
                  const _PlaceholderTab(
                    title: 'Yoga',
                    subtitle: 'Live & recorded mindful movement classes',
                    icon: Icons.self_improvement_rounded,
                  ),
                  const _PlaceholderTab(
                    title: 'Wellness',
                    subtitle: 'Your personalised daily Ayurveda rituals',
                    icon: Icons.favorite_border_rounded,
                  ),
                  const _PlaceholderTab(
                    title: 'Profile',
                    subtitle: 'Manage your health records & preferences',
                    icon: Icons.person_outline_rounded,
                  ),
                ],
              ),
              bottomNavigationBar: _ZemyoraBottomNavBar(
                currentIndex: vm.currentIndex,
                onTap: vm.setTab,
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ZemyoraBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const _ZemyoraBottomNavBar({
    required this.currentIndex,
    required this.onTap,
  });

  static const _items = [
    _NavItemData(
      label: 'Home',
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
    ),
    _NavItemData(
      label: 'Doctors',
      svgAsset: 'assets/svgs/home_doc.svg',
    ),
    _NavItemData(
      label: 'Yoga',
      icon: Icons.self_improvement_rounded,
      activeIcon: Icons.self_improvement_rounded,
    ),
    _NavItemData(
      label: 'Wellness',
      icon: Icons.favorite_border_rounded,
      activeIcon: Icons.favorite_rounded,
    ),
    _NavItemData(
      label: 'Profile',
      icon: Icons.person_outline_rounded,
      activeIcon: Icons.person_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        14.w,
        0,
        14.w,
        bottomInset > 0 ? bottomInset + 6.h : 12.h,
      ),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: const Color(0xFFFAF9F4).withValues(alpha: 0.94),
          borderRadius: BorderRadius.circular(28.r),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.9),
            width: 1.1,
          ),
          boxShadow: [
            BoxShadow(
              color: ZemyoraColors.forestGreen.withValues(alpha: 0.08),
              blurRadius: 18,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(_items.length, (index) {
            final item = _items[index];
            final isSelected = index == currentIndex;
            return Expanded(
              child: GestureDetector(
                onTap: () => onTap(index),
                behavior: HitTestBehavior.opaque,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeOut,
                      padding: EdgeInsets.symmetric(
                        horizontal: isSelected ? 16.w : 10.w,
                        vertical: 5.h,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? ZemyoraColors.forestGreen
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(18.r),
                      ),
                      child: item.svgAsset != null
                          ? SvgPicture.asset(
                              item.svgAsset!,
                              width: 21.sp,
                              height: 21.sp,
                              colorFilter: ColorFilter.mode(
                                isSelected
                                    ? Colors.white
                                    : ZemyoraColors.bodyDark,
                                BlendMode.srcIn,
                              ),
                            )
                          : Icon(
                              isSelected ? item.activeIcon : item.icon,
                              size: 21.sp,
                              color: isSelected
                                  ? Colors.white
                                  : ZemyoraColors.bodyDark,
                            ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      item.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10.5.sp,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w500,
                        color: isSelected
                            ? ZemyoraColors.forestGreen
                            : ZemyoraColors.mutedText,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

class _NavItemData {
  final String label;
  final IconData? icon;
  final IconData? activeIcon;
  final String? svgAsset;

  const _NavItemData({
    required this.label,
    this.icon,
    this.activeIcon,
    this.svgAsset,
  });
}

class _PlaceholderTab extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData? icon;
  final String? svgAsset;

  const _PlaceholderTab({
    required this.title,
    required this.subtitle,
    this.icon,
    this.svgAsset,
  });

  @override
  Widget build(BuildContext context) {
    return ZemyoraBackground(
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Column(
            children: [
              SizedBox(height: 25.h),
              Row(
                children: [
                  ZemyoraLogoMark(size: 28.w),
                  SizedBox(width: 8.w),
                  Text(
                    'Zemyora',
                    style: TextStyle(
                      fontSize: 19.sp,
                      fontWeight: FontWeight.w700,
                      color: ZemyoraColors.forestGreen,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Container(
                width: 72.w,
                height: 72.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: ZemyoraColors.sageRing.withValues(alpha: 0.7),
                ),
                alignment: Alignment.center,
                child: svgAsset != null
                    ? SvgPicture.asset(
                        svgAsset!,
                        width: 32.sp,
                        height: 32.sp,
                        colorFilter: const ColorFilter.mode(
                          ZemyoraColors.forestGreen,
                          BlendMode.srcIn,
                        ),
                      )
                    : Icon(
                        icon,
                        size: 32.sp,
                        color: ZemyoraColors.forestGreen,
                      ),
              ),
              SizedBox(height: 16.h),
              Text(
                title,
                style: TextStyle(
                  fontSize: 22.sp,
                  fontWeight: FontWeight.w800,
                  color: ZemyoraColors.headingDark,
                ),
              ),
              SizedBox(height: 6.h),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13.5.sp,
                  color: ZemyoraColors.mutedText,
                ),
              ),
              const Spacer(),
              SizedBox(height: 80.h),
            ],
          ),
        ),
      ),
    );
  }
}
