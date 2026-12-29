import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:zemyora/features/doc/view_model/doc_view_model.dart';
import 'package:zemyora/features/doc/view_model/doctor_profile_view_model.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';

/// UI screen for Doctor Profile Screen in the Doctor Consultation & Booking feature.
class DoctorProfileScreen extends StatefulWidget {
  static const routeName = '/DoctorProfileScreen';

  final DoctorModel doctor;

  const DoctorProfileScreen({
    super.key,
    required this.doctor,
  });

  @override
  State<DoctorProfileScreen> createState() => _DoctorProfileScreenState();
}

class _DoctorProfileScreenState extends State<DoctorProfileScreen> {
  late final DoctorProfileViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = DoctorProfileViewModel(doctor: widget.doctor);
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  /// Updates user selection (pick date).
  Future<void> _pickDate(BuildContext context, DoctorProfileViewModel vm) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: vm.selectedDate,
      firstDate: now,
      lastDate: now.add(const Duration(days: 60)),
      builder: (ctx, child) {
        return Theme(
          data: Theme.of(ctx).copyWith(
            colorScheme: const ColorScheme.light(
              primary: ZemyoraColors.forestGreen,
              onPrimary: Colors.white,
              surface: ZemyoraColors.creamBadge,
              onSurface: ZemyoraColors.headingDark,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      vm.selectDate(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.transparent,
      ),
      child: ChangeNotifierProvider.value(
        value: _viewModel,
        child: Consumer<DoctorProfileViewModel>(
          builder: (context, vm, _) {
            final doctor = vm.doctor;
            return Scaffold(
              backgroundColor: const Color(0xFFF9F8F3),
              body: ZemyoraBackground(
                child: Column(
                  children: [
                    // Scrollable Hero + Rounded Profile Sheet
                    Expanded(
                      child: SingleChildScrollView(
                        physics: const ClampingScrollPhysics(),
                        child: Column(
                          children: [
                            // Hero Header Section
                            Column(
                              children: [
                                Padding(
                                  padding: EdgeInsets.fromLTRB(
                                    20.w,
                                    30.spMin,
                                    20.w,
                                    0,
                                  ),
                                  child: _ProfileTopBar(
                                    onBack: () => Navigator.maybePop(context),
                                  ),
                                ),
                                SizedBox(height: 8.h),
                                _DoctorHeroSection(doctor: doctor),
                              ],
                            ),
                            // Rounded Content Sheet
                            Container(
                              width: double.infinity,
                              padding: EdgeInsets.fromLTRB(
                                20.w,
                                12.h,
                                20.w,
                                24.h,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF9F8F3),
                                borderRadius: BorderRadius.vertical(
                                  top: Radius.circular(28.r),
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: ZemyoraColors.forestGreen
                                        .withValues(alpha: 0.06),
                                    blurRadius: 18,
                                    offset: const Offset(0, -4),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Center(
                                    child: Container(
                                      width: 38.w,
                                      height: 4.h,
                                      decoration: BoxDecoration(
                                        color: ZemyoraColors.inactiveDot,
                                        borderRadius:
                                            BorderRadius.circular(4.r),
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: 18.h),

                                  // Doctor information
                                  Text(
                                    'Doctor information',
                                    style: TextStyle(
                                      fontSize: 15.5.sp,
                                      fontWeight: FontWeight.w700,
                                      color: ZemyoraColors.headingDark,
                                    ),
                                  ),
                                  SizedBox(height: 12.h),
                                  _DoctorInfoStrip(doctor: doctor),
                                  SizedBox(height: 22.h),

                                  // Choose appointment
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Choose appointment',
                                        style: TextStyle(
                                          fontSize: 15.5.sp,
                                          fontWeight: FontWeight.w700,
                                          color: ZemyoraColors.headingDark,
                                        ),
                                      ),
                                      GestureDetector(
                                        onTap: () => _pickDate(context, vm),
                                        behavior: HitTestBehavior.opaque,
                                        child: Text(
                                          'Calendar',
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
                                  _AppointmentSlotCard(
                                    vm: vm,
                                    onDateTap: () => _pickDate(context, vm),
                                  ),
                                  SizedBox(height: 22.h),

                                  // About the doctor
                                  Text(
                                    'About the doctor',
                                    style: TextStyle(
                                      fontSize: 15.sp,
                                      fontWeight: FontWeight.w700,
                                      color: ZemyoraColors.headingDark,
                                    ),
                                  ),
                                  SizedBox(height: 8.h),
                                  Text(
                                    doctor.about,
                                    style: TextStyle(
                                      fontSize: 12.5.sp,
                                      fontWeight: FontWeight.w400,
                                      color: ZemyoraColors.mutedText,
                                      height: 1.45,
                                    ),
                                  ),
                                  SizedBox(height: 18.h),
                                  Divider(
                                    color: ZemyoraColors.inactiveDot
                                        .withValues(alpha: 0.7),
                                    height: 1,
                                  ),
                                  SizedBox(height: 18.h),

                                  // Consultation options
                                  Text(
                                    'Consultation options',
                                    style: TextStyle(
                                      fontSize: 15.sp,
                                      fontWeight: FontWeight.w700,
                                      color: ZemyoraColors.headingDark,
                                    ),
                                  ),
                                  SizedBox(height: 12.h),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _ConsultationOptionCard(
                                          title: 'Video call',
                                          subtitle: 'Online',
                                          svgAsset: 'assets/svgs/home_doc.svg',
                                          isSelected: vm.consultationType ==
                                              ConsultationType.video,
                                          onTap: () =>
                                              vm.selectConsultationType(
                                            ConsultationType.video,
                                          ),
                                        ),
                                      ),
                                      SizedBox(width: 12.w),
                                      Expanded(
                                        child: _ConsultationOptionCard(
                                          title: 'Audio call',
                                          subtitle: 'Online',
                                          icon: Icons.call_outlined,
                                          isSelected: vm.consultationType ==
                                              ConsultationType.audio,
                                          onTap: () =>
                                              vm.selectConsultationType(
                                            ConsultationType.audio,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 20.h),

                                  // Consultation details
                                  Text(
                                    'Consultation details',
                                    style: TextStyle(
                                      fontSize: 15.sp,
                                      fontWeight: FontWeight.w700,
                                      color: ZemyoraColors.headingDark,
                                    ),
                                  ),
                                  SizedBox(height: 6.h),
                                  Text(
                                    'Select a time and continue to booking.\nTimes shown in India Standard Time.',
                                    style: TextStyle(
                                      fontSize: 12.sp,
                                      fontWeight: FontWeight.w400,
                                      color: ZemyoraColors.mutedText,
                                      height: 1.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Sticky bottom fee + Book appointment bar
                    Container(
                      padding: EdgeInsets.fromLTRB(
                        20.w,
                        12.h,
                        20.w,
                        bottomInset > 0 ? bottomInset + 8.h : 16.h,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF9F8F3),
                        border: Border(
                          top: BorderSide(
                            color: ZemyoraColors.inactiveDot
                                .withValues(alpha: 0.6),
                            width: 1,
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Consultation fee',
                                style: TextStyle(
                                  fontSize: 11.sp,
                                  fontWeight: FontWeight.w400,
                                  color: ZemyoraColors.mutedText,
                                ),
                              ),
                              SizedBox(height: 2.h),
                              Text(
                                doctor.feeLabel,
                                style: TextStyle(
                                  fontSize: 20.sp,
                                  fontWeight: FontWeight.w800,
                                  color: ZemyoraColors.headingDark,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(width: 24.w),
                          Expanded(
                            child: SizedBox(
                              height: 48.h,
                              child: Material(
                                color: ZemyoraColors.forestGreen,
                                borderRadius: BorderRadius.circular(24.r),
                                child: InkWell(
                                  onTap: () => vm.onBookAppointment(context),
                                  borderRadius: BorderRadius.circular(24.r),
                                  child: Center(
                                    child: Text(
                                      'Book appointment',
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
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
            );
          },
        ),
      ),
    );
  }
}

class _ProfileTopBar extends StatelessWidget {
  final VoidCallback onBack;

  const _ProfileTopBar({required this.onBack});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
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
                onTap: onBack,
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
            'Doctor profile',
            style: TextStyle(
              fontSize: 17.sp,
              fontWeight: FontWeight.w700,
              color: ZemyoraColors.headingDark,
            ),
          ),
        ],
      ),
    );
  }
}

class _DoctorHeroSection extends StatelessWidget {
  final DoctorModel doctor;

  const _DoctorHeroSection({required this.doctor});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 224.h,
      width: double.infinity,
      child: Stack(
        alignment: Alignment.bottomRight,
        children: [
          // Doctor portrait flush to right & bottom
          Positioned(
            right: -6.w,
            bottom: 0,
            top: 0,
            child: doctor.hasNetworkImage
                ? Image.network(
                    doctor.imageUrl,
                    width: 220.w,
                    height: 224.h,
                    fit: BoxFit.cover,
                    alignment: Alignment.topCenter,
                    errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                  )
                : SizedBox(
                    width: 180.w,
                    height: 224.h,
                    child: Icon(
                      Icons.person_rounded,
                      size: 120.sp,
                      color: ZemyoraColors.forestGreen.withValues(alpha: 0.22),
                    ),
                  ),
          ),
          // Left-aligned doctor title & metadata
          Positioned(
            left: 20.w,
            bottom: 20.h,
            right: 175.w,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 5.h,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F6EE).withValues(alpha: 0.92),
                    borderRadius: BorderRadius.circular(14.r),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6.w,
                        height: 6.w,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0xFF4A7C59),
                        ),
                      ),
                      SizedBox(width: 6.w),
                      Text(
                        'Online consult',
                        style: TextStyle(
                          fontSize: 10.5.sp,
                          fontWeight: FontWeight.w600,
                          color: ZemyoraColors.headingDark,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 12.h),
                Text(
                  doctor.name,
                  style: TextStyle(
                    fontSize: 23.sp,
                    fontWeight: FontWeight.w800,
                    color: ZemyoraColors.headingDark,
                    height: 1.15,
                    letterSpacing: -0.5,
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  doctor.specialisation,
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w500,
                    color: ZemyoraColors.forestGreen,
                    height: 1.3,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  doctor.qualification,
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w700,
                    color: ZemyoraColors.headingDark,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  'Ayurveda doctor',
                  style: TextStyle(
                    fontSize: 11.sp,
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

class _DoctorInfoStrip extends StatelessWidget {
  final DoctorModel doctor;

  const _DoctorInfoStrip({required this.doctor});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 14.h, horizontal: 8.w),
      decoration: BoxDecoration(
        color: const Color(0xFFE7EDE0),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            Expanded(
              child: _InfoColumn(
                icon: Icons.work_outline_rounded,
                value: doctor.shortExperienceLabel,
                label: 'Experience',
              ),
            ),
            VerticalDivider(
              color: ZemyoraColors.forestGreen.withValues(alpha: 0.14),
              width: 1,
              thickness: 1,
            ),
            Expanded(
              flex: 2,
              child: _InfoColumn(
                icon: Icons.language_rounded,
                value: doctor.languagesShortLabel,
                label: 'Languages',
              ),
            ),
            VerticalDivider(
              color: ZemyoraColors.forestGreen.withValues(alpha: 0.14),
              width: 1,
              thickness: 1,
            ),
            Expanded(
              child: _InfoColumn(
                icon: Icons.access_time_rounded,
                value: doctor.availability,
                label: 'Availability',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoColumn extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _InfoColumn({
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 6.w),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 18.sp,
            color: ZemyoraColors.forestGreen,
          ),
          SizedBox(height: 6.h),
          Text(
            value,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11.5.sp,
              fontWeight: FontWeight.w700,
              color: ZemyoraColors.headingDark,
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            label,
            style: TextStyle(
              fontSize: 10.sp,
              fontWeight: FontWeight.w400,
              color: ZemyoraColors.mutedText,
            ),
          ),
        ],
      ),
    );
  }
}

class _AppointmentSlotCard extends StatelessWidget {
  final DoctorProfileViewModel vm;
  final VoidCallback onDateTap;

  const _AppointmentSlotCard({
    required this.vm,
    required this.onDateTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: const Color(0xFFE5E8DF),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: onDateTap,
            behavior: HitTestBehavior.opaque,
            child: Row(
              children: [
                Icon(
                  Icons.calendar_today_outlined,
                  size: 16.sp,
                  color: ZemyoraColors.headingDark,
                ),
                SizedBox(width: 8.w),
                Text(
                  vm.formattedDate,
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w700,
                    color: ZemyoraColors.headingDark,
                  ),
                ),
                const Spacer(),
                Text(
                  'IST',
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w500,
                    color: ZemyoraColors.mutedText,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 12.h),
          if (vm.isLoadingSlots)
            Padding(
              padding: EdgeInsets.symmetric(vertical: 8.h),
              child: const Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: ZemyoraColors.forestGreen,
                  ),
                ),
              ),
            )
          else if (vm.slots.isEmpty)
            Padding(
              padding: EdgeInsets.symmetric(vertical: 6.h),
              child: Text(
                'No available slots for this date. Try another date.',
                style: TextStyle(
                  fontSize: 12.sp,
                  color: ZemyoraColors.mutedText,
                ),
              ),
            )
          else
            Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              children: vm.slots.take(6).map((slot) {
                final isSelected = slot.label == vm.selectedSlot;
                final disabled = !slot.isAvailable;
                return GestureDetector(
                  onTap: disabled ? null : () => vm.selectSlotOption(slot),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: EdgeInsets.symmetric(
                      horizontal: 14.w,
                      vertical: 9.h,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? ZemyoraColors.forestGreen
                          : disabled
                              ? const Color(0xFFF6F6F0)
                              : Colors.white,
                      borderRadius: BorderRadius.circular(18.r),
                      border: Border.all(
                        color: isSelected
                            ? ZemyoraColors.forestGreen
                            : const Color(0xFFE5E8DF),
                        width: 1,
                      ),
                    ),
                    child: Text(
                      slot.label,
                      style: TextStyle(
                        fontSize: 11.5.sp,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w500,
                        color: isSelected
                            ? Colors.white
                            : disabled
                                ? ZemyoraColors.mutedText.withValues(alpha: 0.5)
                                : ZemyoraColors.headingDark,
                        decoration: disabled
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          SizedBox(height: 10.h),
          Text(
            'Select your preferred time',
            style: TextStyle(
              fontSize: 11.sp,
              fontWeight: FontWeight.w400,
              color: ZemyoraColors.mutedText,
            ),
          ),
        ],
      ),
    );
  }
}

class _ConsultationOptionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData? icon;
  final String? svgAsset;
  final bool isSelected;
  final VoidCallback onTap;

  const _ConsultationOptionCard({
    required this.title,
    required this.subtitle,
    required this.isSelected,
    required this.onTap,
    this.icon,
    this.svgAsset,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFFEFF4E6)
              : Colors.white,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(
            color: isSelected
                ? ZemyoraColors.forestGreen
                : const Color(0xFFE5E8DF),
            width: isSelected ? 1.4 : 1,
          ),
        ),
        child: Row(
          children: [
            if (svgAsset != null)
              SvgPicture.asset(
                svgAsset!,
                width: 20.sp,
                height: 20.sp,
                colorFilter: const ColorFilter.mode(
                  ZemyoraColors.forestGreen,
                  BlendMode.srcIn,
                ),
              )
            else
              Icon(
                icon,
                size: 20.sp,
                color: ZemyoraColors.forestGreen,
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
      ),
    );
  }
}
