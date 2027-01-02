import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora/features/my_appointments/view_model/my_appointments_view_model.dart';
import 'package:zemyora/features/my_appointments/view_model/treatment_plan_view_model.dart';
import 'package:zemyora/widgets/doctor_network_image.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_loader.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';

/// UI screen for Treatment Plan Screen in the My Appointments & Care Plans feature.
class TreatmentPlanScreen extends StatefulWidget {
  static const routeName = '/TreatmentPlanScreen';

  final AppointmentItem? appointment;
  final String? treatmentPlanId;

  const TreatmentPlanScreen({
    super.key,
    this.appointment,
    this.treatmentPlanId,
  });

  @override
  State<TreatmentPlanScreen> createState() => _TreatmentPlanScreenState();
}

class _TreatmentPlanScreenState extends State<TreatmentPlanScreen> {
  late final TreatmentPlanViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = TreatmentPlanViewModel(
      appointment: widget.appointment,
      treatmentPlanId: widget.treatmentPlanId,
    );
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
          body: Consumer<TreatmentPlanViewModel>(
            builder: (context, vm, _) {
              return ZemyoraLoadingOverlay(
                isLoading: vm.isDownloading,
                child: ZemyoraBackground(
                  child: SafeArea(
                  top: false,
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(20.w, 30.spMin, 20.w, 30.h),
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
                                    onTap: () => Navigator.maybePop(context),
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
                                'Treatment plan',
                                style: TextStyle(
                                  fontSize: 17.sp,
                                  fontWeight: FontWeight.w700,
                                  color: ZemyoraColors.headingDark,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 16.h),

                        if (vm.isLoading)
                          Padding(
                            padding: EdgeInsets.symmetric(vertical: 48.h),
                            child: const Center(
                              child: CircularProgressIndicator(
                                color: ZemyoraColors.forestGreen,
                              ),
                            ),
                          )
                        else if (!vm.hasPlan)
                          Padding(
                            padding: EdgeInsets.symmetric(vertical: 40.h),
                            child: _FrostedBox(
                              padding: EdgeInsets.all(24.w),
                              child: Column(
                                children: [
                                  Container(
                                    width: 60.w,
                                    height: 60.w,
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Color(0xFFE4ECD9),
                                    ),
                                    alignment: Alignment.center,
                                    child: Icon(
                                      Icons.spa_outlined,
                                      size: 28.sp,
                                      color: ZemyoraColors.forestGreen,
                                    ),
                                  ),
                                  SizedBox(height: 14.h),
                                  Text(
                                    'No treatment plan yet',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 16.5.sp,
                                      fontWeight: FontWeight.w800,
                                      color: ZemyoraColors.headingDark,
                                    ),
                                  ),
                                  SizedBox(height: 6.h),
                                  Text(
                                    vm.errorMessage ??
                                        'Your personalised Ayurvedic treatment plan will appear here once issued by your doctor.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 12.5.sp,
                                      height: 1.45,
                                      color: ZemyoraColors.mutedText,
                                    ),
                                  ),
                                  if (vm.errorMessage != null) ...[
                                    SizedBox(height: 14.h),
                                    TextButton(
                                      onPressed: vm.loadTreatmentPlan,
                                      child: const Text(
                                        'Retry',
                                        style: TextStyle(
                                          color: ZemyoraColors.forestGreen,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          )
                        else ...[
                        // Doctor card
                        _FrostedBox(
                          padding: EdgeInsets.all(14.w),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(18.r),
                                child: vm.doctorImageUrl.startsWith('assets/')
                                    ? Image.asset(
                                        vm.doctorImageUrl,
                                        width: 60.w,
                                        height: 60.w,
                                        fit: BoxFit.cover,
                                        alignment: Alignment.topCenter,
                                      )
                                    : DoctorNetworkImage(
                                        imageUrl: vm.doctorImageUrl,
                                        width: 60.w,
                                        height: 60.w,
                                      ),
                              ),
                              SizedBox(width: 14.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      vm.doctorName.isEmpty
                                          ? 'Doctor'
                                          : vm.doctorName,
                                      style: TextStyle(
                                        fontSize: 15.sp,
                                        fontWeight: FontWeight.w700,
                                        color: ZemyoraColors.headingDark,
                                      ),
                                    ),
                                    if (vm.doctorSubtitle.isNotEmpty) ...[
                                      SizedBox(height: 3.h),
                                      Text(
                                        vm.doctorSubtitle,
                                        style: TextStyle(
                                          fontSize: 11.5.sp,
                                          color: ZemyoraColors.mutedText,
                                        ),
                                      ),
                                    ],
                                    if (vm.issuedDateLabel.isNotEmpty) ...[
                                      SizedBox(height: 3.h),
                                      Text(
                                        vm.issuedDateLabel,
                                        style: TextStyle(
                                          fontSize: 11.5.sp,
                                          color: ZemyoraColors.mutedText,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 12.h),

                        // Patient & duration card
                        _FrostedBox(
                          padding: EdgeInsets.all(16.w),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 38.w,
                                    height: 38.w,
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Color(0xFFE2EAD5),
                                    ),
                                    alignment: Alignment.center,
                                    child: Icon(
                                      Icons.favorite_border_rounded,
                                      size: 19.sp,
                                      color: ZemyoraColors.forestGreen,
                                    ),
                                  ),
                                  SizedBox(width: 12.w),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          vm.patientName.isEmpty
                                              ? 'Patient'
                                              : vm.patientName,
                                          style: TextStyle(
                                            fontSize: 14.5.sp,
                                            fontWeight: FontWeight.w700,
                                            color: ZemyoraColors.headingDark,
                                          ),
                                        ),
                                        SizedBox(height: 2.h),
                                        Text(
                                          'Personalised Ayurveda care',
                                          style: TextStyle(
                                            fontSize: 11.5.sp,
                                            color: ZemyoraColors.mutedText,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (vm.badgeLabel.isNotEmpty)
                                    Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 14.w,
                                        vertical: 5.h,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFDFEAD4),
                                        borderRadius:
                                            BorderRadius.circular(14.r),
                                      ),
                                      child: Text(
                                        vm.badgeLabel,
                                        style: TextStyle(
                                          fontSize: 11.sp,
                                          fontWeight: FontWeight.w700,
                                          color: ZemyoraColors.forestGreen,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              if (vm.planDurationLabel.isNotEmpty) ...[
                                Padding(
                                  padding: EdgeInsets.symmetric(vertical: 12.h),
                                  child: Divider(
                                    color: ZemyoraColors.inactiveDot
                                        .withValues(alpha: 0.65),
                                    height: 1,
                                  ),
                                ),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Plan duration',
                                      style: TextStyle(
                                        fontSize: 12.sp,
                                        color: ZemyoraColors.mutedText,
                                      ),
                                    ),
                                    Text(
                                      vm.planDurationLabel,
                                      style: TextStyle(
                                        fontSize: 12.5.sp,
                                        fontWeight: FontWeight.w700,
                                        color: ZemyoraColors.headingDark,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                        SizedBox(height: 20.h),

                        // Personalised diet plan header
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Personalised diet plan',
                              style: TextStyle(
                                fontSize: 15.5.sp,
                                fontWeight: FontWeight.w700,
                                color: ZemyoraColors.headingDark,
                              ),
                            ),
                            Text(
                              'Daily meals',
                              style: TextStyle(
                                fontSize: 11.5.sp,
                                fontWeight: FontWeight.w600,
                                color: ZemyoraColors.forestGreen,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 10.h),

                        // Diet plan list card
                        _FrostedBox(
                          padding: EdgeInsets.symmetric(
                            horizontal: 14.w,
                            vertical: 14.h,
                          ),
                          child: vm.dietPlan.isEmpty
                              ? Padding(
                                  padding: EdgeInsets.symmetric(vertical: 10.h),
                                  child: Text(
                                    'No diet plan assigned yet.',
                                    style: TextStyle(
                                      fontSize: 12.5.sp,
                                      color: ZemyoraColors.mutedText,
                                    ),
                                  ),
                                )
                              : Column(
                                  children:
                                      List.generate(vm.dietPlan.length, (i) {
                              final meal = vm.dietPlan[i];
                              final isLast = i == vm.dietPlan.length - 1;
                              return Column(
                                children: [
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        width: 38.w,
                                        height: 38.w,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFE4ECD8),
                                          borderRadius:
                                              BorderRadius.circular(11.r),
                                        ),
                                        alignment: Alignment.center,
                                        child: Icon(
                                          Icons.eco_outlined,
                                          size: 19.sp,
                                          color: ZemyoraColors.forestGreen,
                                        ),
                                      ),
                                      SizedBox(width: 12.w),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                Text(
                                                  meal.title,
                                                  style: TextStyle(
                                                    fontSize: 13.5.sp,
                                                    fontWeight: FontWeight.w700,
                                                    color: ZemyoraColors
                                                        .headingDark,
                                                  ),
                                                ),
                                                Text(
                                                  meal.time,
                                                  style: TextStyle(
                                                    fontSize: 11.5.sp,
                                                    fontWeight: FontWeight.w700,
                                                    color: ZemyoraColors
                                                        .forestGreen,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            SizedBox(height: 3.h),
                                            Text(
                                              meal.description,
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
                                  if (!isLast)
                                    Padding(
                                      padding: EdgeInsets.symmetric(
                                        vertical: 14.h,
                                      ),
                                      child: Divider(
                                        color: ZemyoraColors.inactiveDot
                                            .withValues(alpha: 0.55),
                                        height: 1,
                                      ),
                                    ),
                                ],
                              );
                            }),
                          ),
                        ),
                        SizedBox(height: 20.h),

                        // Daily wellness routine
                        Text(
                          'Daily wellness routine',
                          style: TextStyle(
                            fontSize: 15.5.sp,
                            fontWeight: FontWeight.w700,
                            color: ZemyoraColors.headingDark,
                          ),
                        ),
                        SizedBox(height: 10.h),
                        _FrostedBox(
                          padding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 14.h,
                          ),
                          child: Column(
                            children: [
                              if (vm.dailyRoutines.isEmpty)
                                Row(
                                  children: [
                                    Icon(
                                      Icons.self_improvement_rounded,
                                      size: 20.sp,
                                      color: ZemyoraColors.mutedText,
                                    ),
                                    SizedBox(width: 12.w),
                                    Text(
                                      'No daily routine assigned yet.',
                                      style: TextStyle(
                                        fontSize: 12.5.sp,
                                        color: ZemyoraColors.mutedText,
                                      ),
                                    ),
                                  ],
                                )
                              else
                                ...List.generate(vm.dailyRoutines.length, (i) {
                                  return Column(
                                    children: [
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.self_improvement_rounded,
                                            size: 20.sp,
                                            color: ZemyoraColors.headingDark,
                                          ),
                                          SizedBox(width: 12.w),
                                          Expanded(
                                            child: Text(
                                              vm.dailyRoutines[i],
                                              style: TextStyle(
                                                fontSize: 13.5.sp,
                                                fontWeight: FontWeight.w700,
                                                color:
                                                    ZemyoraColors.headingDark,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      if (i < vm.dailyRoutines.length - 1)
                                        Padding(
                                          padding: EdgeInsets.symmetric(
                                            vertical: 12.h,
                                          ),
                                          child: Divider(
                                            color: ZemyoraColors.inactiveDot
                                                .withValues(alpha: 0.55),
                                            height: 1,
                                          ),
                                        ),
                                    ],
                                  );
                                }),
                              if (vm.followUpDateLabel.isNotEmpty) ...[
                                Padding(
                                  padding: EdgeInsets.symmetric(vertical: 14.h),
                                  child: Divider(
                                    color: ZemyoraColors.inactiveDot
                                        .withValues(alpha: 0.55),
                                    height: 1,
                                  ),
                                ),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.calendar_today_outlined,
                                      size: 18.sp,
                                      color: ZemyoraColors.headingDark,
                                    ),
                                    SizedBox(width: 12.w),
                                    Expanded(
                                      child: Text(
                                        'Follow-up review',
                                        style: TextStyle(
                                          fontSize: 13.5.sp,
                                          fontWeight: FontWeight.w700,
                                          color: ZemyoraColors.headingDark,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      vm.followUpDateLabel,
                                      style: TextStyle(
                                        fontSize: 12.sp,
                                        fontWeight: FontWeight.w700,
                                        color: ZemyoraColors.forestGreen,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                        if (vm.footerNote.isNotEmpty) ...[
                          SizedBox(height: 16.h),
                          Text(
                            vm.footerNote,
                            style: TextStyle(
                              fontSize: 11.5.sp,
                              color: ZemyoraColors.mutedText,
                            ),
                          ),
                        ],
                        if (vm.canDownload) ...[
                          SizedBox(height: 20.h),
                          SizedBox(
                            width: double.infinity,
                            height: 52.h,
                            child: Material(
                              color: ZemyoraColors.forestGreen,
                              borderRadius: BorderRadius.circular(26.r),
                              child: InkWell(
                                onTap: vm.isDownloading
                                    ? null
                                    : () => vm.onDownloadTreatmentPlan(context),
                                borderRadius: BorderRadius.circular(26.r),
                                child: Padding(
                                  padding:
                                      EdgeInsets.symmetric(horizontal: 22.w),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.download_rounded,
                                        color: Colors.white,
                                        size: 19.sp,
                                      ),
                                      SizedBox(width: 8.w),
                                      Text(
                                        'Download treatment plan PDF',
                                        style: TextStyle(
                                          fontSize: 14.sp,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                        ],
                      ],
                    ),
                  ),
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

class _FrostedBox extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const _FrostedBox({
    required this.child,
    required this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: const Color(0xFFFAF9F4).withValues(alpha: 0.90),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.9),
          width: 1.1,
        ),
      ),
      child: child,
    );
  }
}
