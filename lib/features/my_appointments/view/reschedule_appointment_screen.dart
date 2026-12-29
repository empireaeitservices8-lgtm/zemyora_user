import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:zemyora/features/my_appointments/view_model/book_appointment_view_model.dart';
import 'package:zemyora/features/my_appointments/view_model/my_appointments_view_model.dart';
import 'package:zemyora/features/my_appointments/view_model/reschedule_appointment_view_model.dart';
import 'package:zemyora/widgets/doctor_network_image.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';

/// UI screen for Reschedule Appointment Screen in the My Appointments & Care Plans feature.
class RescheduleAppointmentScreen extends StatefulWidget {
  static const routeName = '/RescheduleAppointmentScreen';

  final AppointmentItem appointment;

  const RescheduleAppointmentScreen({
    super.key,
    required this.appointment,
  });

  @override
  State<RescheduleAppointmentScreen> createState() =>
      _RescheduleAppointmentScreenState();
}

class _RescheduleAppointmentScreenState
    extends State<RescheduleAppointmentScreen> {
  late final RescheduleAppointmentViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = RescheduleAppointmentViewModel(
      appointment: widget.appointment,
    );
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  /// Updates user selection (pick date).
  Future<void> _pickDate(
    BuildContext context,
    RescheduleAppointmentViewModel vm,
  ) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: vm.selectedDate,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 90)),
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
      vm.selectDate(picked, recenterStrip: true);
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
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: ZemyoraBackground(
            child: Consumer<RescheduleAppointmentViewModel>(
              builder: (context, vm, _) {
                final item = vm.appointment;

                return Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: EdgeInsets.fromLTRB(20.w, 30.spMin, 20.w, 20.h),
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
                                      color:
                                          Colors.white.withValues(alpha: 0.94),
                                      shape: const CircleBorder(),
                                      child: InkWell(
                                        onTap: () =>
                                            Navigator.maybePop(context),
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
                                    'Reschedule appointment',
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

                            // Doctor summary card
                            Container(
                              width: double.infinity,
                              padding: EdgeInsets.all(14.w),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFAF9F4)
                                    .withValues(alpha: 0.90),
                                borderRadius: BorderRadius.circular(20.r),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.9),
                                  width: 1.1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  ClipOval(
                                    child: DoctorNetworkImage(
                                      imageUrl: item.doctor.imageUrl,
                                      width: 50.w,
                                      height: 50.w,
                                    ),
                                  ),
                                  SizedBox(width: 12.w),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.doctor.name,
                                          style: TextStyle(
                                            fontSize: 14.5.sp,
                                            fontWeight: FontWeight.w700,
                                            color: ZemyoraColors.headingDark,
                                          ),
                                        ),
                                        SizedBox(height: 2.h),
                                        Text(
                                          item.consultationType,
                                          style: TextStyle(
                                            fontSize: 12.sp,
                                            color: ZemyoraColors.mutedText,
                                          ),
                                        ),
                                        SizedBox(height: 1.h),
                                        Text(
                                          item.patientName,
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
                            ),
                            SizedBox(height: 12.h),

                            // Current appointment card
                            Container(
                              width: double.infinity,
                              padding: EdgeInsets.all(14.w),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFAF9F4)
                                    .withValues(alpha: 0.90),
                                borderRadius: BorderRadius.circular(18.r),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.9),
                                  width: 1.1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.calendar_today_outlined,
                                    size: 18.sp,
                                    color: ZemyoraColors.forestGreen,
                                  ),
                                  SizedBox(width: 12.w),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Current appointment',
                                          style: TextStyle(
                                            fontSize: 13.sp,
                                            fontWeight: FontWeight.w700,
                                            color: ZemyoraColors.headingDark,
                                          ),
                                        ),
                                        SizedBox(height: 2.h),
                                        Text(
                                          item.dateTimeLabel,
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
                            ),
                            SizedBox(height: 20.h),

                            // Select new date
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Select new date',
                                  style: TextStyle(
                                    fontSize: 15.sp,
                                    fontWeight: FontWeight.w700,
                                    color: ZemyoraColors.headingDark,
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () => _pickDate(context, vm),
                                  behavior: HitTestBehavior.opaque,
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        vm.monthYearLabel,
                                        style: TextStyle(
                                          fontSize: 12.5.sp,
                                          fontWeight: FontWeight.w600,
                                          color: ZemyoraColors.headingDark,
                                        ),
                                      ),
                                      SizedBox(width: 8.w),
                                      Icon(
                                        Icons.calendar_today_outlined,
                                        size: 17.sp,
                                        color: ZemyoraColors.forestGreen,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 12.h),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: vm.visibleDates.map((date) {
                                final isSelected =
                                    vm.isSameDay(date, vm.selectedDate);
                                final isPast = vm.isPastDate(date);
                                return _RescheduleDatePill(
                                  date: date,
                                  isSelected: isSelected,
                                  isPast: isPast,
                                  onTap: () => vm.selectDate(date),
                                );
                              }).toList(),
                            ),
                            SizedBox(height: 20.h),

                            // Select new time
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Select new time',
                                  style: TextStyle(
                                    fontSize: 15.sp,
                                    fontWeight: FontWeight.w700,
                                    color: ZemyoraColors.headingDark,
                                  ),
                                ),
                                Text(
                                  'IST',
                                  style: TextStyle(
                                    fontSize: 11.5.sp,
                                    fontWeight: FontWeight.w500,
                                    color: ZemyoraColors.mutedText,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 12.h),
                            if (vm.isLoadingSlots)
                              Padding(
                                padding: EdgeInsets.symmetric(vertical: 18.h),
                                child: const Center(
                                  child: CircularProgressIndicator(
                                    color: ZemyoraColors.forestGreen,
                                  ),
                                ),
                              )
                            else if (vm.timeSlots.isEmpty)
                              Container(
                                width: double.infinity,
                                padding: EdgeInsets.all(14.w),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFAF9F4)
                                      .withValues(alpha: 0.9),
                                  borderRadius: BorderRadius.circular(14.r),
                                  border: Border.all(
                                    color: const Color(0xFFE5E8DF),
                                  ),
                                ),
                                child: Text(
                                  'No available time slots for this date.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 12.5.sp,
                                    color: ZemyoraColors.mutedText,
                                  ),
                                ),
                              )
                            else
                              GridView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                padding: EdgeInsets.zero,
                                itemCount: vm.timeSlots.length,
                                gridDelegate:
                                    SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 3,
                                  crossAxisSpacing: 10.w,
                                  mainAxisSpacing: 10.h,
                                  childAspectRatio: 2.65,
                                ),
                                itemBuilder: (context, index) {
                                  final option = vm.timeSlots[index];
                                  final isSelected =
                                      option.label == vm.selectedSlot;
                                  return _RescheduleTimePill(
                                    option: option,
                                    isSelected: isSelected,
                                    onTap: () => vm.selectSlot(option),
                                  );
                                },
                              ),
                            SizedBox(height: 20.h),

                            // New appointment summary
                            Text(
                              'New appointment',
                              style: TextStyle(
                                fontSize: 15.sp,
                                fontWeight: FontWeight.w700,
                                color: ZemyoraColors.headingDark,
                              ),
                            ),
                            SizedBox(height: 10.h),
                            Container(
                              width: double.infinity,
                              padding: EdgeInsets.all(14.w),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFAF9F4)
                                    .withValues(alpha: 0.90),
                                borderRadius: BorderRadius.circular(18.r),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.9),
                                  width: 1.1,
                                ),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: EdgeInsets.only(top: 2.h),
                                    child: Icon(
                                      Icons.calendar_today_outlined,
                                      size: 18.sp,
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
                                          vm.newLongDateLabel,
                                          style: TextStyle(
                                            fontSize: 13.5.sp,
                                            fontWeight: FontWeight.w700,
                                            color: ZemyoraColors.headingDark,
                                          ),
                                        ),
                                        SizedBox(height: 3.h),
                                        Text(
                                          '${vm.selectedSlot} IST · ${item.consultationType}',
                                          style: TextStyle(
                                            fontSize: 12.sp,
                                            color: ZemyoraColors.bodyDark,
                                          ),
                                        ),
                                        SizedBox(height: 3.h),
                                        Text(
                                          'Available — takes effect on confirmation.',
                                          style: TextStyle(
                                            fontSize: 11.sp,
                                            color: ZemyoraColors.mutedText,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Confirm reschedule CTA
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        20.w,
                        8.h,
                        20.w,
                        bottomInset > 0 ? bottomInset + 12.h : 18.h,
                      ),
                      child: SizedBox(
                        width: double.infinity,
                        height: 54.h,
                        child: Material(
                          color: ZemyoraColors.forestGreen,
                          borderRadius: BorderRadius.circular(28.r),
                          child: InkWell(
                            onTap: vm.isSubmitting
                                ? null
                                : () => vm.onConfirmReschedule(context),
                            borderRadius: BorderRadius.circular(28.r),
                            child: Padding(
                              padding: EdgeInsets.symmetric(horizontal: 24.w),
                              child: vm.isSubmitting
                                  ? const Center(
                                      child: SizedBox(
                                        width: 22,
                                        height: 22,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2.2,
                                          color: Colors.white,
                                        ),
                                      ),
                                    )
                                  : Stack(
                                      alignment: Alignment.center,
                                      children: [
                                        Text(
                                          'Confirm reschedule',
                                          style: TextStyle(
                                            fontSize: 15.sp,
                                            fontWeight: FontWeight.w700,
                                            color: Colors.white,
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
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _RescheduleDatePill extends StatelessWidget {
  final DateTime date;
  final bool isSelected;
  final bool isPast;
  final VoidCallback onTap;

  const _RescheduleDatePill({
    required this.date,
    required this.isSelected,
    required this.isPast,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final dayNumber = DateFormat('d').format(date);
    final weekday = DateFormat('EEE').format(date);

    return GestureDetector(
      onTap: isPast ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 60.w,
        height: isSelected ? 76.h : 64.h,
        decoration: BoxDecoration(
          color: isSelected
              ? ZemyoraColors.forestGreen
              : Colors.white.withValues(alpha: isPast ? 0.65 : 0.95),
          borderRadius: BorderRadius.circular(30.r),
          border: isSelected
              ? null
              : Border.all(color: const Color(0xFFE5E8DF), width: 1),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              dayNumber,
              style: TextStyle(
                fontSize: 17.sp,
                fontWeight: FontWeight.w800,
                color: isSelected
                    ? Colors.white
                    : isPast
                        ? ZemyoraColors.mutedText.withValues(alpha: 0.55)
                        : ZemyoraColors.headingDark,
              ),
            ),
            SizedBox(height: 2.h),
            Text(
              weekday,
              style: TextStyle(
                fontSize: 11.sp,
                fontWeight: FontWeight.w500,
                color: isSelected
                    ? Colors.white.withValues(alpha: 0.9)
                    : isPast
                        ? ZemyoraColors.mutedText.withValues(alpha: 0.55)
                        : ZemyoraColors.mutedText,
              ),
            ),
            if (isSelected) ...[
              SizedBox(height: 4.h),
              Container(
                width: 4.5.w,
                height: 4.5.w,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFFE4ECD6),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _RescheduleTimePill extends StatelessWidget {
  final TimeSlotOption option;
  final bool isSelected;
  final VoidCallback onTap;

  const _RescheduleTimePill({
    required this.option,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final disabled = !option.isAvailable;

    return GestureDetector(
      onTap: disabled ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected
              ? ZemyoraColors.forestGreen
              : disabled
                  ? const Color(0xFFF9F9F5)
                  : Colors.white,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(
            color: isSelected
                ? ZemyoraColors.forestGreen
                : const Color(0xFFE5E8DF),
            width: 1,
          ),
        ),
        child: Text(
          option.label,
          style: TextStyle(
            fontSize: 12.sp,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected
                ? Colors.white
                : disabled
                    ? ZemyoraColors.mutedText.withValues(alpha: 0.55)
                    : ZemyoraColors.headingDark,
            decoration:
                disabled ? TextDecoration.lineThrough : TextDecoration.none,
            decorationColor: ZemyoraColors.mutedText.withValues(alpha: 0.65),
          ),
        ),
      ),
    );
  }
}
