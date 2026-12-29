import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:zemyora/features/my_appointments/view_model/book_appointment_view_model.dart';
import 'package:zemyora/features/doc/view_model/doctor_profile_view_model.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';

/// UI screen for Book Appointment Screen in the My Appointments & Care Plans feature.
class BookAppointmentScreen extends StatefulWidget {
  static const routeName = '/BookAppointmentScreen';

  final BookAppointmentParams params;

  const BookAppointmentScreen({
    super.key,
    required this.params,
  });

  @override
  State<BookAppointmentScreen> createState() => _BookAppointmentScreenState();
}

class _BookAppointmentScreenState extends State<BookAppointmentScreen> {
  late final BookAppointmentViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = BookAppointmentViewModel(params: widget.params);
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  /// Updates user selection (pick date).
  Future<void> _pickDate(
    BuildContext context,
    BookAppointmentViewModel vm,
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
        child: Consumer<BookAppointmentViewModel>(
          builder: (context, vm, _) {
            final doctor = vm.doctor;

            return Scaffold(
              backgroundColor: const Color(0xFFF3F4EB),
              body: ZemyoraBackground(
                child: Column(
                  children: [
                    // Hero Header Area
                    Padding(
                      padding: EdgeInsets.fromLTRB(20.w, 30.spMin, 20.w, 0),
                      child: _BookingTopBar(
                        onBack: () => Navigator.maybePop(context),
                      ),
                    ),
                    SizedBox(
                      height: 224.h,
                      width: double.infinity,
                      child: Stack(
                        alignment: Alignment.bottomRight,
                        children: [
                          // Doctor portrait flush right & bottom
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
                                    errorBuilder: (_, __, ___) =>
                                        const SizedBox.shrink(),
                                  )
                                : SizedBox(
                                    width: 180.w,
                                    height: 224.h,
                                    child: Icon(
                                      Icons.person_rounded,
                                      size: 120.sp,
                                      color: ZemyoraColors.forestGreen
                                          .withValues(alpha: 0.22),
                                    ),
                                  ),
                          ),
                          // Left-aligned qualification, name & specialisation
                          Positioned(
                            left: 20.w,
                            top: 24.h,
                            right: 175.w,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 14.w,
                                    vertical: 5.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF5F6EE)
                                        .withValues(alpha: 0.94),
                                    borderRadius: BorderRadius.circular(14.r),
                                  ),
                                  child: Text(
                                    doctor.qualification,
                                    style: TextStyle(
                                      fontSize: 10.5.sp,
                                      fontWeight: FontWeight.w700,
                                      color: ZemyoraColors.headingDark,
                                    ),
                                  ),
                                ),
                                SizedBox(height: 12.h),
                                Text(
                                  doctor.name,
                                  style: TextStyle(
                                    fontSize: 21.sp,
                                    fontWeight: FontWeight.w800,
                                    color: ZemyoraColors.headingDark,
                                    height: 1.15,
                                    letterSpacing: -0.4,
                                  ),
                                ),
                                SizedBox(height: 5.h),
                                Text(
                                  doctor.specialisation,
                                  style: TextStyle(
                                    fontSize: 12.5.sp,
                                    fontWeight: FontWeight.w500,
                                    color: ZemyoraColors.forestGreen,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Rounded Booking Sheet
                    Expanded(
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Color(0xFFF6F6EE),
                              Color(0xFFEDF1E3),
                            ],
                          ),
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
                        child: SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          padding: EdgeInsets.fromLTRB(
                            20.w,
                            12.h,
                            20.w,
                            bottomInset > 0 ? bottomInset + 16.h : 22.h,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Drag handle
                              Center(
                                child: Container(
                                  width: 38.w,
                                  height: 4.h,
                                  decoration: BoxDecoration(
                                    color: ZemyoraColors.inactiveDot,
                                    borderRadius: BorderRadius.circular(4.r),
                                  ),
                                ),
                              ),
                              SizedBox(height: 16.h),

                              // Select date header
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Select date',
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
                              SizedBox(height: 14.h),

                              // 5-Day Date Strip
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: vm.visibleDates.map((date) {
                                  final isSelected =
                                      vm.isSameDay(date, vm.selectedDate);
                                  final isPast = vm.isPastDate(date);
                                  return _DatePillItem(
                                    date: date,
                                    isSelected: isSelected,
                                    isPast: isPast,
                                    onTap: () => vm.selectDate(date),
                                  );
                                }).toList(),
                              ),
                              SizedBox(height: 22.h),

                              // Select time header
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Select time',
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

                              // Time Slot Grid (from API)
                              if (vm.isLoadingSlots)
                                Padding(
                                  padding: EdgeInsets.symmetric(vertical: 20.h),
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
                              else if (vm.timeSlots.isEmpty)
                                Padding(
                                  padding: EdgeInsets.symmetric(vertical: 12.h),
                                  child: Text(
                                    'No time slots available for this date. Please pick another date.',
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
                                    return _TimeSlotPill(
                                      option: option,
                                      isSelected: isSelected,
                                      onTap: () => vm.selectSlot(option),
                                    );
                                  },
                                ),
                              SizedBox(height: 22.h),

                              // Consultation type
                              Text(
                                'Consultation type',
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
                                    child: _ConsultationRadioPill(
                                      label: 'Video call',
                                      icon: Icons.videocam_outlined,
                                      isSelected: vm.consultationType ==
                                          ConsultationType.video,
                                      onTap: () => vm.selectConsultationType(
                                        ConsultationType.video,
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 12.w),
                                  Expanded(
                                    child: _ConsultationRadioPill(
                                      label: 'Audio call',
                                      icon: Icons.call_outlined,
                                      isSelected: vm.consultationType ==
                                          ConsultationType.audio,
                                      onTap: () => vm.selectConsultationType(
                                        ConsultationType.audio,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 22.h),

                              // Summary row
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    vm.summaryLabel,
                                    style: TextStyle(
                                      fontSize: 12.sp,
                                      fontWeight: FontWeight.w500,
                                      color: ZemyoraColors.mutedText,
                                    ),
                                  ),
                                  Text(
                                    doctor.feeLabel,
                                    style: TextStyle(
                                      fontSize: 15.5.sp,
                                      fontWeight: FontWeight.w800,
                                      color: ZemyoraColors.forestGreen,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 16.h),

                              // Slide-to-Continue button with draggable calendar knob
                              _SlideToContinueButton(
                                label: 'Continue',
                                onCompleted: () => vm.onContinue(context),
                              ),
                            ],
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
    );
  }
}

class _BookingTopBar extends StatelessWidget {
  final VoidCallback onBack;

  const _BookingTopBar({required this.onBack});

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
            'Book appointment',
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

class _DatePillItem extends StatelessWidget {
  final DateTime date;
  final bool isSelected;
  final bool isPast;
  final VoidCallback onTap;

  const _DatePillItem({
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
        height: isSelected ? 78.h : 66.h,
        decoration: BoxDecoration(
          color: isSelected
              ? ZemyoraColors.forestGreen
              : Colors.white.withValues(alpha: isPast ? 0.65 : 0.95),
          borderRadius: BorderRadius.circular(30.r),
          border: isSelected
              ? null
              : Border.all(
                  color: const Color(0xFFE5E8DF),
                  width: 1,
                ),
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
              SizedBox(height: 5.h),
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

class _TimeSlotPill extends StatelessWidget {
  final TimeSlotOption option;
  final bool isSelected;
  final VoidCallback onTap;

  const _TimeSlotPill({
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

class _ConsultationRadioPill extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _ConsultationRadioPill({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        height: 50.h,
        padding: EdgeInsets.symmetric(horizontal: 14.w),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFD8E5CF) : Colors.white,
          borderRadius: BorderRadius.circular(25.r),
          border: Border.all(
            color: isSelected
                ? ZemyoraColors.forestGreen
                : const Color(0xFFE5E8DF),
            width: isSelected ? 1.2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 19.sp,
              color: ZemyoraColors.headingDark,
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.5.sp,
                  fontWeight: FontWeight.w700,
                  color: ZemyoraColors.headingDark,
                ),
              ),
            ),
            Container(
              width: 18.w,
              height: 18.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected
                      ? ZemyoraColors.forestGreen
                      : ZemyoraColors.inactiveDot,
                  width: 1.5,
                ),
              ),
              alignment: Alignment.center,
              child: isSelected
                  ? Container(
                      width: 9.w,
                      height: 9.w,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: ZemyoraColors.forestGreen,
                      ),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _SlideToContinueButton extends StatefulWidget {
  final String label;
  final VoidCallback onCompleted;

  const _SlideToContinueButton({
    required this.label,
    required this.onCompleted,
  });

  @override
  State<_SlideToContinueButton> createState() => _SlideToContinueButtonState();
}

class _SlideToContinueButtonState extends State<_SlideToContinueButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _snapController;
  Animation<double>? _snapAnimation;
  double _dragPosition = 0.0;
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    _snapController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 240),
    )..addListener(() {
        if (_snapAnimation != null) {
          setState(() {
            _dragPosition = _snapAnimation!.value;
          });
        }
      });
  }

  @override
  void dispose() {
    _snapController.dispose();
    super.dispose();
  }

  void _animateTo(double target, {VoidCallback? onDone}) {
    _snapController.stop();
    _snapAnimation = Tween<double>(begin: _dragPosition, end: target).animate(
      CurvedAnimation(parent: _snapController, curve: Curves.easeOutCubic),
    );
    _snapController.forward(from: 0).whenComplete(() {
      onDone?.call();
    });
  }

  @override
  Widget build(BuildContext context) {
    final trackHeight = 58.h;
    final knobSize = 44.w;
    final edgePadding = 7.w;

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxTravel =
            (constraints.maxWidth - knobSize - edgePadding * 2).clamp(1.0, double.infinity);
        final progress = (_dragPosition / maxTravel).clamp(0.0, 1.0);
        final labelOpacity = (1.0 - progress * 1.4).clamp(0.0, 1.0);

        return Container(
          width: double.infinity,
          height: trackHeight,
          decoration: BoxDecoration(
            color: ZemyoraColors.forestGreen,
            borderRadius: BorderRadius.circular(30.r),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Subtle lighter green progress fill behind the dragged knob
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                width: (edgePadding * 2 + knobSize + _dragPosition)
                    .clamp(0.0, constraints.maxWidth),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.08 * progress),
                    borderRadius: BorderRadius.circular(30.r),
                  ),
                ),
              ),

              // Centered label
              Opacity(
                opacity: labelOpacity,
                child: Text(
                  widget.label,
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),

              // Right arrow indicator
              Positioned(
                right: 22.w,
                child: Opacity(
                  opacity: labelOpacity,
                  child: Icon(
                    Icons.arrow_forward_rounded,
                    color: Colors.white,
                    size: 20.sp,
                  ),
                ),
              ),

              // Draggable calendar knob
              Positioned(
                left: edgePadding + _dragPosition,
                child: GestureDetector(
                  onHorizontalDragStart: (_) {
                    if (_completed) return;
                    _snapController.stop();
                  },
                  onHorizontalDragUpdate: (details) {
                    if (_completed) return;
                    setState(() {
                      _dragPosition =
                          (_dragPosition + details.delta.dx).clamp(0.0, maxTravel);
                    });
                  },
                  onHorizontalDragEnd: (_) {
                    if (_completed) return;
                    if (_dragPosition >= maxTravel * 0.72) {
                      setState(() => _completed = true);
                      HapticFeedback.mediumImpact();
                      _animateTo(maxTravel, onDone: () {
                        widget.onCompleted();
                        Future<void>.delayed(
                          const Duration(milliseconds: 450),
                          () {
                            if (!mounted) return;
                            setState(() => _completed = false);
                            _animateTo(0.0);
                          },
                        );
                      });
                    } else {
                      _animateTo(0.0);
                    }
                  },
                  child: Container(
                    width: knobSize,
                    height: knobSize,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFFE4ECD6),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.14),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      _completed
                          ? Icons.check_rounded
                          : Icons.calendar_today_outlined,
                      size: 19.sp,
                      color: ZemyoraColors.forestGreen,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
