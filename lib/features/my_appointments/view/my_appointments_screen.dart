import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora/features/main_page/view/main_page_screen.dart';
import 'package:zemyora/features/my_appointments/view/appointment_details_screen.dart';
import 'package:zemyora/features/my_appointments/view/cancellation_details_screen.dart';
import 'package:zemyora/features/my_appointments/view/completed_details_screen.dart';
import 'package:zemyora/features/my_appointments/view/prescription_screen.dart';
import 'package:zemyora/features/my_appointments/view_model/my_appointments_view_model.dart';
import 'package:zemyora/widgets/doctor_network_image.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';

/// UI screen for My Appointments Screen in the My Appointments & Care Plans feature.
class MyAppointmentsScreen extends StatefulWidget {
  static const routeName = '/MyAppointmentsScreen';

  final AppointmentStatus initialTab;

  const MyAppointmentsScreen({
    super.key,
    this.initialTab = AppointmentStatus.upcoming,
  });

  @override
  State<MyAppointmentsScreen> createState() => _MyAppointmentsScreenState();
}

class _MyAppointmentsScreenState extends State<MyAppointmentsScreen> {
  late final MyAppointmentsViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = MyAppointmentsViewModel(initialTab: widget.initialTab);
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  void _handleBack(BuildContext context) {
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    } else {
      Navigator.pushReplacementNamed(context, MainPageScreen.routeName);
    }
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
            child: Consumer<MyAppointmentsViewModel>(
              builder: (context, vm, _) {
                final items = vm.filteredAppointments;

                return SafeArea(
                  top: false,
                  child: RefreshIndicator(
                    color: ZemyoraColors.forestGreen,
                    onRefresh: () => vm.loadAppointments(),
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      padding: EdgeInsets.fromLTRB(20.w, 30.spMin, 20.w, 32.h),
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
                                  color: Colors.white.withValues(alpha: 0.94),
                                  shape: const CircleBorder(),
                                  child: InkWell(
                                    onTap: () => _handleBack(context),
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
                                'My appointments',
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

                        // 3-tab filter pills
                        Row(
                          children: [
                            Expanded(
                              child: _TabPill(
                                label: 'Upcoming',
                                isSelected: vm.selectedTab ==
                                    AppointmentStatus.upcoming,
                                onTap: () =>
                                    vm.setTab(AppointmentStatus.upcoming),
                              ),
                            ),
                            SizedBox(width: 10.w),
                            Expanded(
                              child: _TabPill(
                                label: 'Completed',
                                isSelected: vm.selectedTab ==
                                    AppointmentStatus.completed,
                                onTap: () =>
                                    vm.setTab(AppointmentStatus.completed),
                              ),
                            ),
                            SizedBox(width: 10.w),
                            Expanded(
                              child: _TabPill(
                                label: 'Cancelled',
                                isSelected: vm.selectedTab ==
                                    AppointmentStatus.cancelled,
                                onTap: () =>
                                    vm.setTab(AppointmentStatus.cancelled),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 22.h),

                        // Section heading
                        Text(
                          vm.sectionTitle,
                          style: TextStyle(
                            fontSize: 15.5.sp,
                            fontWeight: FontWeight.w700,
                            color: ZemyoraColors.headingDark,
                          ),
                        ),
                        SizedBox(height: 12.h),

                        if (vm.isLoading)
                          Padding(
                            padding: EdgeInsets.symmetric(vertical: 48.h),
                            child: const Center(
                              child: CircularProgressIndicator(
                                color: ZemyoraColors.forestGreen,
                              ),
                            ),
                          )
                        else if (vm.errorMessage != null && items.isEmpty)
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.all(20.w),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFAF9F4)
                                  .withValues(alpha: 0.88),
                              borderRadius: BorderRadius.circular(20.r),
                              border: Border.all(color: Colors.white),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  vm.errorMessage!,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 13.sp,
                                    color: ZemyoraColors.mutedText,
                                  ),
                                ),
                                SizedBox(height: 10.h),
                                TextButton(
                                  onPressed: () => vm.loadAppointments(),
                                  child: const Text(
                                    'Retry',
                                    style: TextStyle(
                                      color: ZemyoraColors.forestGreen,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )
                        else if (items.isEmpty)
                          _EmptyAppointmentsCard(status: vm.selectedTab)
                        else if (vm.selectedTab == AppointmentStatus.upcoming)
                          ...items.map(
                            (item) => Padding(
                              padding: EdgeInsets.only(bottom: 14.h),
                              child: _UpcomingAppointmentCard(
                                item: item,
                                onViewDetails: () async {
                                  final cancelled = await Navigator.pushNamed(
                                    context,
                                    AppointmentDetailsScreen.routeName,
                                    arguments: item,
                                  );
                                  if (cancelled == true) {
                                    vm.setTab(AppointmentStatus.cancelled);
                                  } else {
                                    vm.loadAppointments();
                                  }
                                },
                                onReschedule: () =>
                                    vm.onReschedule(context, item),
                                onCancel: () => vm.onOpenCancel(context, item),
                              ),
                            ),
                          )
                        else if (vm.selectedTab == AppointmentStatus.completed)
                          ...items.map(
                            (item) => Padding(
                              padding: EdgeInsets.only(bottom: 16.h),
                              child: GestureDetector(
                                onTap: () => Navigator.pushNamed(
                                  context,
                                  CompletedDetailsScreen.routeName,
                                  arguments: item,
                                ),
                                child: _CompletedAppointmentCard(
                                  item: item,
                                  onViewPrescription: () => Navigator.pushNamed(
                                    context,
                                    PrescriptionScreen.routeName,
                                    arguments: item,
                                  ),
                                  onBookFollowUp: () =>
                                      vm.onBookAgain(context, item),
                                ),
                              ),
                            ),
                          )
                        else
                          ...items.map(
                            (item) => Padding(
                              padding: EdgeInsets.only(bottom: 16.h),
                              child: _CancelledAppointmentCard(
                                item: item,
                                onViewDetails: () => Navigator.pushNamed(
                                  context,
                                  CancellationDetailsScreen.routeName,
                                  arguments: item,
                                ),
                                onBookAgain: () =>
                                    vm.onBookAgain(context, item),
                              ),
                            ),
                          ),

                        // Join when available card (on Upcoming tab)
                        if (vm.selectedTab == AppointmentStatus.upcoming &&
                            items.isNotEmpty) ...[
                          SizedBox(height: 6.h),
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.all(18.w),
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
                                Row(
                                  children: [
                                    Icon(
                                      Icons.notifications_none_rounded,
                                      size: 20.sp,
                                      color: ZemyoraColors.headingDark,
                                    ),
                                    SizedBox(width: 10.w),
                                    Text(
                                      'Join when available',
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.w700,
                                        color: ZemyoraColors.headingDark,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 8.h),
                                Text(
                                  'The consultation opens at the scheduled time.',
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
                      ],
                    ),
                  ),
                ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _TabPill extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _TabPill({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        height: 38.h,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected
              ? ZemyoraColors.forestGreen
              : const Color(0xFFFAF9F4).withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(
            color: isSelected
                ? ZemyoraColors.forestGreen
                : const Color(0xFFE5E8DF),
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5.sp,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? Colors.white : ZemyoraColors.mutedText,
          ),
        ),
      ),
    );
  }
}

class _UpcomingAppointmentCard extends StatelessWidget {
  final AppointmentItem item;
  final VoidCallback onViewDetails;
  final VoidCallback onReschedule;
  final VoidCallback onCancel;

  const _UpcomingAppointmentCard({
    required this.item,
    required this.onViewDetails,
    required this.onReschedule,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(18.w),
      decoration: BoxDecoration(
        color: const Color(0xFFFAF9F4).withValues(alpha: 0.90),
        borderRadius: BorderRadius.circular(22.r),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.9),
          width: 1.1,
        ),
        boxShadow: [
          BoxShadow(
            color: ZemyoraColors.forestGreen.withValues(alpha: 0.05),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(18.r),
                child: DoctorNetworkImage(
                  imageUrl: item.doctor.imageUrl,
                  width: 62.w,
                  height: 62.w,
                ),
              ),
              SizedBox(width: 14.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.doctor.name,
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w700,
                        color: ZemyoraColors.headingDark,
                      ),
                    ),
                    SizedBox(height: 3.h),
                    Text(
                      item.consultationType,
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: ZemyoraColors.mutedText,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      item.patientName,
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: ZemyoraColors.mutedText,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Padding(
            padding: EdgeInsets.symmetric(vertical: 14.h),
            child: Divider(
              color: ZemyoraColors.inactiveDot.withValues(alpha: 0.65),
              height: 1,
            ),
          ),
          Row(
            children: [
              Icon(
                Icons.calendar_today_outlined,
                size: 16.sp,
                color: ZemyoraColors.headingDark,
              ),
              SizedBox(width: 8.w),
              Text(
                item.dateTimeLabel,
                style: TextStyle(
                  fontSize: 12.5.sp,
                  fontWeight: FontWeight.w700,
                  color: ZemyoraColors.headingDark,
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          SizedBox(
            width: double.infinity,
            height: 48.h,
            child: Material(
              color: ZemyoraColors.forestGreen,
              borderRadius: BorderRadius.circular(24.r),
              child: InkWell(
                onTap: onViewDetails,
                borderRadius: BorderRadius.circular(24.r),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 22.w),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Text(
                        'View Details',
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Icon(
                          Icons.arrow_forward_rounded,
                          color: Colors.white,
                          size: 19.sp,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SizedBox(height: 12.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              GestureDetector(
                onTap: onReschedule,
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                  child: Text(
                    'Reschedule',
                    style: TextStyle(
                      fontSize: 11.5.sp,
                      fontWeight: FontWeight.w700,
                      color: ZemyoraColors.headingDark,
                    ),
                  ),
                ),
              ),
              Text(
                '·',
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w700,
                  color: ZemyoraColors.mutedText,
                ),
              ),
              GestureDetector(
                onTap: onCancel,
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                  child: Text(
                    'Cancel',
                    style: TextStyle(
                      fontSize: 11.5.sp,
                      fontWeight: FontWeight.w700,
                      color: ZemyoraColors.headingDark,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CompletedAppointmentCard extends StatelessWidget {
  final AppointmentItem item;
  final VoidCallback onViewPrescription;
  final VoidCallback onBookFollowUp;

  const _CompletedAppointmentCard({
    required this.item,
    required this.onViewPrescription,
    required this.onBookFollowUp,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(18.w),
          decoration: BoxDecoration(
            color: const Color(0xFFFAF9F4).withValues(alpha: 0.90),
            borderRadius: BorderRadius.circular(22.r),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.9),
              width: 1.1,
            ),
            boxShadow: [
              BoxShadow(
                color: ZemyoraColors.forestGreen.withValues(alpha: 0.05),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(18.r),
                    child: DoctorNetworkImage(
                      imageUrl: item.doctor.imageUrl,
                      width: 66.w,
                      height: 66.w,
                    ),
                  ),
                  SizedBox(width: 14.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.doctor.name,
                          style: TextStyle(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w700,
                            color: ZemyoraColors.headingDark,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          '${item.doctor.qualification} · ${item.doctor.specialisation}',
                          style: TextStyle(
                            fontSize: 11.5.sp,
                            color: ZemyoraColors.mutedText,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          item.consultationType,
                          style: TextStyle(
                            fontSize: 11.5.sp,
                            color: ZemyoraColors.mutedText,
                          ),
                        ),
                        SizedBox(height: 8.h),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 14.w,
                            vertical: 4.h,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFDFEAD4),
                            borderRadius: BorderRadius.circular(14.r),
                          ),
                          child: Text(
                            'Completed',
                            style: TextStyle(
                              fontSize: 11.sp,
                              fontWeight: FontWeight.w700,
                              color: ZemyoraColors.forestGreen,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              Padding(
                padding: EdgeInsets.symmetric(vertical: 14.h),
                child: Divider(
                  color: ZemyoraColors.inactiveDot.withValues(alpha: 0.65),
                  height: 1,
                ),
              ),
              Text(
                'Visit information',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w700,
                  color: ZemyoraColors.headingDark,
                ),
              ),
              SizedBox(height: 10.h),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.calendar_today_outlined,
                    size: 17.sp,
                    color: ZemyoraColors.headingDark,
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.longDateLabel,
                          style: TextStyle(
                            fontSize: 13.5.sp,
                            fontWeight: FontWeight.w700,
                            color: ZemyoraColors.headingDark,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          item.timeOnlyLabel,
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
              Padding(
                padding: EdgeInsets.symmetric(vertical: 14.h),
                child: Divider(
                  color: ZemyoraColors.inactiveDot.withValues(alpha: 0.65),
                  height: 1,
                ),
              ),
              _MetaRow(label: 'Patient', value: item.patientName),
              SizedBox(height: 8.h),
              _MetaRow(
                label: 'Consultation fee',
                value: '${item.doctor.feeLabel} · Paid',
              ),
              SizedBox(height: 18.h),
              Row(
                children: [
                  Expanded(
                    flex: 11,
                    child: SizedBox(
                      height: 44.h,
                      child: Material(
                        color: ZemyoraColors.forestGreen,
                        borderRadius: BorderRadius.circular(22.r),
                        child: InkWell(
                          onTap: onViewPrescription,
                          borderRadius: BorderRadius.circular(22.r),
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 10.w),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.description_outlined,
                                  color: Colors.white,
                                  size: 16.sp,
                                ),
                                SizedBox(width: 6.w),
                                Flexible(
                                  child: Text(
                                    'View prescription',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12.sp,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    flex: 10,
                    child: SizedBox(
                      height: 44.h,
                      child: OutlinedButton(
                        onPressed: onBookFollowUp,
                        style: OutlinedButton.styleFrom(
                          backgroundColor: Colors.white,
                          side: const BorderSide(
                            color: ZemyoraColors.forestGreen,
                            width: 1.1,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(22.r),
                          ),
                          padding: EdgeInsets.symmetric(horizontal: 10.w),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.calendar_today_outlined,
                              size: 15.sp,
                              color: ZemyoraColors.headingDark,
                            ),
                            SizedBox(width: 6.w),
                            Flexible(
                              child: Text(
                                'Book follow-up',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w700,
                                  color: ZemyoraColors.headingDark,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CancelledAppointmentCard extends StatelessWidget {
  final AppointmentItem item;
  final VoidCallback onViewDetails;
  final VoidCallback onBookAgain;

  const _CancelledAppointmentCard({
    required this.item,
    required this.onViewDetails,
    required this.onBookAgain,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Main cancelled card
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(18.w),
          decoration: BoxDecoration(
            color: const Color(0xFFFAF9F4).withValues(alpha: 0.90),
            borderRadius: BorderRadius.circular(22.r),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.9),
              width: 1.1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(18.r),
                    child: DoctorNetworkImage(
                      imageUrl: item.doctor.imageUrl,
                      width: 62.w,
                      height: 62.w,
                    ),
                  ),
                  SizedBox(width: 14.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.doctor.name,
                          style: TextStyle(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w700,
                            color: ZemyoraColors.headingDark,
                          ),
                        ),
                        SizedBox(height: 3.h),
                        Text(
                          item.consultationType,
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: ZemyoraColors.mutedText,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          item.patientName,
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: ZemyoraColors.mutedText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              Padding(
                padding: EdgeInsets.symmetric(vertical: 14.h),
                child: Divider(
                  color: ZemyoraColors.inactiveDot.withValues(alpha: 0.65),
                  height: 1,
                ),
              ),
              Row(
                children: [
                  Icon(
                    Icons.calendar_today_outlined,
                    size: 16.sp,
                    color: ZemyoraColors.headingDark,
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      item.dateTimeLabel,
                      style: TextStyle(
                        fontSize: 12.5.sp,
                        fontWeight: FontWeight.w700,
                        color: ZemyoraColors.headingDark,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 10.h),
              Align(
                alignment: Alignment.centerRight,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 14.w,
                    vertical: 5.h,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF6E2E0),
                    borderRadius: BorderRadius.circular(14.r),
                  ),
                  child: Text(
                    'Cancelled',
                    style: TextStyle(
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFFA83B33),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 14.h),
              Row(
                children: [
                  Expanded(
                    flex: 9,
                    child: SizedBox(
                      height: 44.h,
                      child: OutlinedButton(
                        onPressed: onViewDetails,
                        style: OutlinedButton.styleFrom(
                          backgroundColor: Colors.white,
                          side: const BorderSide(
                            color: ZemyoraColors.forestGreen,
                            width: 1.1,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(22.r),
                          ),
                          padding: EdgeInsets.symmetric(horizontal: 10.w),
                        ),
                        child: Text(
                          'View details',
                          style: TextStyle(
                            fontSize: 12.5.sp,
                            fontWeight: FontWeight.w700,
                            color: ZemyoraColors.headingDark,
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    flex: 12,
                    child: SizedBox(
                      height: 44.h,
                      child: Material(
                        color: ZemyoraColors.forestGreen,
                        borderRadius: BorderRadius.circular(22.r),
                        child: InkWell(
                          onTap: onBookAgain,
                          borderRadius: BorderRadius.circular(22.r),
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 16.w),
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                Text(
                                  'Book again',
                                  style: TextStyle(
                                    fontSize: 12.5.sp,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: Icon(
                                    Icons.arrow_forward_rounded,
                                    color: Colors.white,
                                    size: 17.sp,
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
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MetaRow extends StatelessWidget {
  final String label;
  final String value;

  const _MetaRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12.sp,
            color: ZemyoraColors.mutedText,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 12.5.sp,
            fontWeight: FontWeight.w700,
            color: ZemyoraColors.headingDark,
          ),
        ),
      ],
    );
  }
}

class _EmptyAppointmentsCard extends StatelessWidget {
  final AppointmentStatus status;

  const _EmptyAppointmentsCard({required this.status});

  @override
  Widget build(BuildContext context) {
    final label = status == AppointmentStatus.upcoming
        ? 'No upcoming appointments'
        : status == AppointmentStatus.completed
            ? 'No completed appointments yet'
            : 'No cancelled appointments';

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 34.h),
      decoration: BoxDecoration(
        color: const Color(0xFFFAF9F4).withValues(alpha: 0.86),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: Colors.white, width: 1.1),
      ),
      child: Column(
        children: [
          Icon(
            Icons.calendar_today_outlined,
            size: 34.sp,
            color: ZemyoraColors.mutedText,
          ),
          SizedBox(height: 10.h),
          Text(
            label,
            style: TextStyle(
              fontSize: 14.5.sp,
              fontWeight: FontWeight.w700,
              color: ZemyoraColors.headingDark,
            ),
          ),
        ],
      ),
    );
  }
}
