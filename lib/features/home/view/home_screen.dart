import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:zemyora/features/my_appointments/view/my_appointments_screen.dart';
import 'package:zemyora/features/my_appointments/view/prescription_screen.dart';
import 'package:zemyora/features/my_appointments/view_model/my_appointments_view_model.dart';
import 'package:zemyora/features/home/view_model/home_view_model.dart';
import 'package:zemyora/features/profile/view/help_and_support_screen.dart';
import 'package:zemyora/features/profile/view/notifications_screen.dart';
import 'package:zemyora/features/profile/view/refer_and_earn_screen.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';

/// UI screen for Home Screen in the Home Dashboard feature.
class HomeScreen extends StatefulWidget {
  final ValueChanged<int>? onSwitchTab;

  const HomeScreen({
    super.key,
    this.onSwitchTab,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final HomeViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = HomeViewModel();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _viewModel,
      child: ZemyoraBackground(
        child: SafeArea(
          top: false,
          bottom: false,
          child: Consumer<HomeViewModel>(
            builder: (context, vm, _) {
              return RefreshIndicator(
                color: ZemyoraColors.forestGreen,
                onRefresh: vm.loadDashboard,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  padding: EdgeInsets.fromLTRB(20.w, 30.spMin, 20.w, 112.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header row: Logo + Bell + Avatar
                      _HomeTopHeader(
                        initials: vm.userInitials,
                        unreadCount: vm.unreadNotificationsCount,
                        onNotificationTap: () {
                          vm.clearNotificationBadge();
                          Navigator.pushNamed(
                            context,
                            NotificationsScreen.routeName,
                          );
                        },
                        onProfileTap: () => widget.onSwitchTab?.call(4),
                      ),
                      SizedBox(height: 18.h),

                      // Greeting
                      Text(
                        vm.greetingHeadline,
                        style: TextStyle(
                          fontSize: 24.sp,
                          fontWeight: FontWeight.w800,
                          color: ZemyoraColors.headingDark,
                          letterSpacing: -0.5,
                          height: 1.15,
                        ),
                      ),
                    SizedBox(height: 4.h),
                    Text(
                      'What would you like to focus on today?',
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w400,
                        color: ZemyoraColors.mutedText,
                      ),
                    ),
                    SizedBox(height: 18.h),

                    // Daily Practice Banner Card
                    _DailyPracticeBanner(
                      onExploreClasses: () => widget.onSwitchTab?.call(2),
                    ),
                    SizedBox(height: 22.h),

                    // Consult a Doctor
                    const _SectionTitle('Consult a Doctor'),
                    SizedBox(height: 10.h),
                    _ConsultDoctorCard(
                      onFindDoctors: () => widget.onSwitchTab?.call(1),
                    ),
                    SizedBox(height: 22.h),

                    // Explore your care (2x2 grid)
                    const _SectionTitle('Explore your care'),
                    SizedBox(height: 10.h),
                    Row(
                      children: [
                        Expanded(
                          child: _ExploreCareTile(
                            icon: Icons.calendar_today_outlined,
                            title: 'My Appointments',
                            subtitle: 'Track your visits',
                            onTap: () => Navigator.pushNamed(
                              context,
                              MyAppointmentsScreen.routeName,
                            ),
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: _ExploreCareTile(
                            icon: Icons.self_improvement_rounded,
                            title: 'Yoga & meditation',
                            subtitle: 'Live & recorded',
                            onTap: () => widget.onSwitchTab?.call(2),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12.h),
                    Row(
                      children: [
                        Expanded(
                          child: _ExploreCareTile(
                            icon: Icons.eco_outlined,
                            title: 'Prakriti test',
                            subtitle: 'Know your type',
                            onTap: () => widget.onSwitchTab?.call(3),
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: _ExploreCareTile(
                            icon: Icons.favorite_border_rounded,
                            title: 'Wellness plans',
                            subtitle: 'Personalised care',
                            onTap: () => widget.onSwitchTab?.call(3),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 22.h),

                    // Your health essentials
                    const _SectionTitle('Your health essentials'),
                    SizedBox(height: 10.h),
                    Row(
                      children: [
                        Expanded(
                          child: _EssentialChipCard(
                            icon: Icons.description_outlined,
                            title: 'Health records',
                            onTap: () => widget.onSwitchTab?.call(4),
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: _EssentialChipCard(
                            icon: Icons.auto_awesome_outlined,
                            title: 'Membership',
                            onTap: () => widget.onSwitchTab?.call(4),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 22.h),

                    // Today's wellness
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const _SectionTitle("Today's wellness"),
                        GestureDetector(
                          onTap: () => widget.onSwitchTab?.call(3),
                          behavior: HitTestBehavior.opaque,
                          child: Text(
                            'View plan',
                            style: TextStyle(
                              fontSize: 12.5.sp,
                              fontWeight: FontWeight.w600,
                              color: ZemyoraColors.forestGreen,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 10.h),
                    _DailyRoutineCard(vm: vm),
                    SizedBox(height: 22.h),

                    // Your recent activity
                    const _SectionTitle('Your recent activity'),
                    SizedBox(height: 10.h),
                    _ActivityListCard(
                      icon: Icons.description_outlined,
                      title: 'Prescriptions',
                      subtitle: 'View doctor prescriptions',
                      onTap: () => Navigator.pushNamed(
                        context,
                        PrescriptionScreen.routeName,
                      ),
                    ),
                    SizedBox(height: 10.h),
                    _ActivityListCard(
                      icon: Icons.calendar_today_outlined,
                      title: 'Appointment history',
                      subtitle: 'View past consultations',
                      onTap: () => Navigator.pushNamed(
                        context,
                        MyAppointmentsScreen.routeName,
                        arguments: AppointmentStatus.completed,
                      ),
                    ),
                    SizedBox(height: 18.h),

                    // Refer & earn
                    _ReferAndEarnCard(
                      onTap: () => Navigator.pushNamed(
                        context,
                        ReferAndEarnScreen.routeName,
                      ),
                    ),
                    SizedBox(height: 16.h),

                    // Help & support button
                    SizedBox(
                      width: double.infinity,
                      height: 48.h,
                      child: OutlinedButton(
                        onPressed: () => Navigator.pushNamed(
                          context,
                          HelpAndSupportScreen.routeName,
                        ),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(
                            color: ZemyoraColors.forestGreen
                                .withValues(alpha: 0.65),
                            width: 1.1,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24.r),
                          ),
                          foregroundColor: ZemyoraColors.headingDark,
                        ),
                        child: Text(
                          'Help & support',
                          style: TextStyle(
                            fontSize: 13.5.sp,
                            fontWeight: FontWeight.w600,
                            color: ZemyoraColors.headingDark,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _HomeTopHeader extends StatelessWidget {
  final String initials;
  final int unreadCount;
  final VoidCallback onNotificationTap;
  final VoidCallback onProfileTap;

  const _HomeTopHeader({
    required this.initials,
    required this.unreadCount,
    required this.onNotificationTap,
    required this.onProfileTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        ZemyoraLogoMark(size: 28.w),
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
        const Spacer(),
        GestureDetector(
          onTap: onNotificationTap,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 40.w,
                height: 40.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.92),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: Icon(
                  Icons.notifications_none_rounded,
                  size: 20.sp,
                  color: ZemyoraColors.headingDark,
                ),
              ),
              if (unreadCount > 0)
                Positioned(
                  top: -2.h,
                  right: -2.w,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 5.w,
                      vertical: 1.h,
                    ),
                    constraints: BoxConstraints(
                      minWidth: 16.w,
                      minHeight: 16.w,
                    ),
                    decoration: const BoxDecoration(
                      shape: BoxShape.rectangle,
                      borderRadius: BorderRadius.all(Radius.circular(10)),
                      color: Color(0xFFD9822B),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      unreadCount > 99 ? '99+' : '$unreadCount',
                      style: TextStyle(
                        fontSize: 9.5.sp,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        SizedBox(width: 10.w),
        GestureDetector(
          onTap: onProfileTap,
          child: Container(
            width: 40.w,
            height: 40.w,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0xFFDCE6CE),
            ),
            alignment: Alignment.center,
            child: Text(
              initials,
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w700,
                color: ZemyoraColors.forestGreen,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _DailyPracticeBanner extends StatelessWidget {
  final VoidCallback onExploreClasses;

  const _DailyPracticeBanner({required this.onExploreClasses});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: ZemyoraColors.forestGreen,
        borderRadius: BorderRadius.circular(22.r),
        boxShadow: [
          BoxShadow(
            color: ZemyoraColors.forestGreen.withValues(alpha: 0.18),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(left: 4.w, right: 10.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'DAILY PRACTICE',
                    style: TextStyle(
                      fontSize: 9.5.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white.withValues(alpha: 0.78),
                      letterSpacing: 1.1,
                    ),
                  ),
                  SizedBox(height: 6.h),
                  Text(
                    'A moment\nfor yourself.',
                    style: TextStyle(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      height: 1.15,
                      letterSpacing: -0.3,
                    ),
                  ),
                  SizedBox(height: 6.h),
                  Text(
                    'Yoga & mindful movement',
                    style: TextStyle(
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w400,
                      color: Colors.white.withValues(alpha: 0.8),
                    ),
                  ),
                  SizedBox(height: 14.h),
                  Material(
                    color: const Color(0xFFEFF4E4),
                    borderRadius: BorderRadius.circular(20.r),
                    child: InkWell(
                      onTap: onExploreClasses,
                      borderRadius: BorderRadius.circular(20.r),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 14.w,
                          vertical: 8.h,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Explore classes',
                              style: TextStyle(
                                fontSize: 11.5.sp,
                                fontWeight: FontWeight.w700,
                                color: ZemyoraColors.forestGreen,
                              ),
                            ),
                            SizedBox(width: 8.w),
                            Icon(
                              Icons.arrow_forward_rounded,
                              size: 14.sp,
                              color: ZemyoraColors.forestGreen,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          ClipRRect(
            borderRadius: BorderRadius.circular(16.r),
            child: Image.asset(
              'assets/images/get_started_hero.jpg',
              width: 132.w,
              height: 136.h,
              fit: BoxFit.cover,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;

  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 16.sp,
        fontWeight: FontWeight.w700,
        color: ZemyoraColors.headingDark,
        letterSpacing: -0.2,
      ),
    );
  }
}

class _FrostedCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double borderRadius;
  final VoidCallback? onTap;

  const _FrostedCard({
    required this.child,
    this.padding,
    this.borderRadius = 20,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius.r);
    return Material(
      color: const Color(0xFFFAF9F4).withValues(alpha: 0.80),
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          width: double.infinity,
          padding: padding ?? EdgeInsets.all(14.w),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.9),
              width: 1.1,
            ),
            boxShadow: [
              BoxShadow(
                color: ZemyoraColors.forestGreen.withValues(alpha: 0.04),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}

class _ConsultDoctorCard extends StatelessWidget {
  final VoidCallback onFindDoctors;

  const _ConsultDoctorCard({required this.onFindDoctors});

  @override
  Widget build(BuildContext context) {
    return _FrostedCard(
      padding: EdgeInsets.all(16.w),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 46.w,
                height: 46.w,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFFE2EAD5),
                ),
                alignment: Alignment.center,
                child: SvgPicture.asset(
                  'assets/svgs/home_doc.svg',
                  width: 22.sp,
                  height: 22.sp,
                  colorFilter: const ColorFilter.mode(
                    ZemyoraColors.forestGreen,
                    BlendMode.srcIn,
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ayurveda Specialists',
                      style: TextStyle(
                        fontSize: 14.5.sp,
                        fontWeight: FontWeight.w700,
                        color: ZemyoraColors.headingDark,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      'Video & audio consultation',
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w400,
                        color: ZemyoraColors.mutedText,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Align(
            alignment: Alignment.centerRight,
            child: Material(
              color: ZemyoraColors.forestGreen,
              borderRadius: BorderRadius.circular(20.r),
              child: InkWell(
                onTap: onFindDoctors,
                borderRadius: BorderRadius.circular(20.r),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 18.w,
                    vertical: 9.h,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Find Doctors',
                        style: TextStyle(
                          fontSize: 12.5.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: 15.sp,
                        color: Colors.white,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExploreCareTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ExploreCareTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return _FrostedCard(
      onTap: onTap,
      borderRadius: 18,
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 14.h),
      child: Row(
        children: [
          Container(
            width: 36.w,
            height: 36.w,
            decoration: BoxDecoration(
              color: const Color(0xFFE4ECD8),
              borderRadius: BorderRadius.circular(10.r),
            ),
            alignment: Alignment.center,
            child: Icon(
              icon,
              size: 18.sp,
              color: ZemyoraColors.forestGreen,
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5.sp,
                    fontWeight: FontWeight.w700,
                    color: ZemyoraColors.headingDark,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10.5.sp,
                    fontWeight: FontWeight.w400,
                    color: ZemyoraColors.mutedText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EssentialChipCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _EssentialChipCard({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return _FrostedCard(
      onTap: onTap,
      borderRadius: 16,
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 13.h),
      child: Row(
        children: [
          Icon(
            icon,
            size: 18.sp,
            color: ZemyoraColors.forestGreen,
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12.5.sp,
                fontWeight: FontWeight.w600,
                color: ZemyoraColors.headingDark,
              ),
            ),
          ),
          Icon(
            Icons.chevron_right_rounded,
            size: 18.sp,
            color: ZemyoraColors.mutedText,
          ),
        ],
      ),
    );
  }
}

class _DailyRoutineCard extends StatelessWidget {
  final HomeViewModel vm;

  const _DailyRoutineCard({required this.vm});

  @override
  Widget build(BuildContext context) {
    return _FrostedCard(
      padding: EdgeInsets.all(16.w),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Your daily routine',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w700,
                  color: ZemyoraColors.headingDark,
                ),
              ),
              Text(
                vm.routineCountLabel,
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                  color: ZemyoraColors.forestGreen,
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          ClipRRect(
            borderRadius: BorderRadius.circular(4.r),
            child: LinearProgressIndicator(
              value: vm.routineProgress,
              minHeight: 4.5.h,
              backgroundColor: const Color(0xFFDFE4D8),
              valueColor: const AlwaysStoppedAnimation<Color>(
                ZemyoraColors.forestGreen,
              ),
            ),
          ),
          SizedBox(height: 14.h),
          if (vm.isLoadingDashboard && vm.dailyRoutine.isEmpty)
            Padding(
              padding: EdgeInsets.symmetric(vertical: 12.h),
              child: const Center(
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    color: ZemyoraColors.forestGreen,
                  ),
                ),
              ),
            )
          else if (vm.dailyRoutine.isEmpty)
            Padding(
              padding: EdgeInsets.symmetric(vertical: 8.h),
              child: Text(
                'No routine tasks scheduled for today.',
                style: TextStyle(
                  fontSize: 12.5.sp,
                  color: ZemyoraColors.mutedText,
                ),
              ),
            )
          else
            ...List.generate(vm.dailyRoutine.length, (index) {
            final item = vm.dailyRoutine[index];
            final isLast = index == vm.dailyRoutine.length - 1;
            final isLater = !item.isCompleted && item.defaultStatus == 'Later';
            return Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 12.h),
              child: GestureDetector(
                onTap: () => vm.toggleRoutineItem(index),
                behavior: HitTestBehavior.opaque,
                child: Row(
                  children: [
                    Container(
                      width: 19.w,
                      height: 19.w,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: item.isCompleted
                            ? ZemyoraColors.forestGreen.withValues(alpha: 0.14)
                            : Colors.transparent,
                        border: Border.all(
                          color: item.isCompleted
                              ? ZemyoraColors.forestGreen
                              : ZemyoraColors.inactiveDot,
                          width: 1.3,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: item.isCompleted
                          ? Icon(
                              Icons.check_rounded,
                              size: 12.sp,
                              color: ZemyoraColors.forestGreen,
                            )
                          : null,
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: Text(
                        item.title,
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w500,
                          color: item.isCompleted
                              ? ZemyoraColors.headingDark
                              : ZemyoraColors.bodyDark,
                        ),
                      ),
                    ),
                    Text(
                      item.statusLabel,
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight:
                            isLater ? FontWeight.w500 : FontWeight.w700,
                        color: isLater
                            ? ZemyoraColors.mutedText
                            : ZemyoraColors.forestGreen,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _ActivityListCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ActivityListCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return _FrostedCard(
      onTap: onTap,
      borderRadius: 18,
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
      child: Row(
        children: [
          Icon(
            icon,
            size: 20.sp,
            color: ZemyoraColors.forestGreen,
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
                    fontSize: 11.5.sp,
                    fontWeight: FontWeight.w400,
                    color: ZemyoraColors.mutedText,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.chevron_right_rounded,
            size: 20.sp,
            color: ZemyoraColors.mutedText,
          ),
        ],
      ),
    );
  }
}

class _ReferAndEarnCard extends StatelessWidget {
  final VoidCallback onTap;

  const _ReferAndEarnCard({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return _FrostedCard(
      onTap: onTap,
      padding: EdgeInsets.all(16.w),
      child: Row(
        children: [
          Container(
            width: 44.w,
            height: 44.w,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0xFFE2EAD5),
            ),
            alignment: Alignment.center,
            child: Icon(
              Icons.auto_awesome_outlined,
              size: 20.sp,
              color: ZemyoraColors.forestGreen,
            ),
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Refer & earn',
                  style: TextStyle(
                    fontSize: 14.5.sp,
                    fontWeight: FontWeight.w700,
                    color: ZemyoraColors.headingDark,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  'Share wellness with friends.',
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w400,
                    color: ZemyoraColors.mutedText,
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  'View referral rewards',
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w700,
                    color: ZemyoraColors.forestGreen,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
