import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora/features/wellness/view_model/wellness_view_model.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';

class WellnessScreen extends StatefulWidget {
  const WellnessScreen({super.key});

  @override
  State<WellnessScreen> createState() => _WellnessScreenState();
}

class _WellnessScreenState extends State<WellnessScreen> {
  late final WellnessViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = WellnessViewModel();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  void _openPrakritiSelector(BuildContext context, WellnessViewModel vm) {
    const options = ['Vata', 'Pitta', 'Kapha', 'Vata–Pitta'];
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFFFAF9F4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20.w,
            16.h,
            20.w,
            MediaQuery.of(sheetContext).padding.bottom + 20.h,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Select Your Primary Dosha',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w800,
                  color: ZemyoraColors.headingDark,
                ),
              ),
              SizedBox(height: 6.h),
              Text(
                'Personalise your daily Ayurveda rituals and diet cues.',
                style: TextStyle(
                  fontSize: 13.sp,
                  color: ZemyoraColors.mutedText,
                ),
              ),
              SizedBox(height: 14.h),
              ...options.map((dosha) {
                final selected = vm.primaryDosha == dosha;
                return Padding(
                  padding: EdgeInsets.only(bottom: 8.h),
                  child: ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14.r),
                      side: BorderSide(
                        color: selected
                            ? ZemyoraColors.forestGreen
                            : ZemyoraColors.inactiveDot,
                      ),
                    ),
                    tileColor: selected ? const Color(0xFFEFF4E4) : Colors.white,
                    title: Text(
                      dosha,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                        color: ZemyoraColors.headingDark,
                      ),
                    ),
                    trailing: selected
                        ? const Icon(
                            Icons.check_circle_rounded,
                            color: ZemyoraColors.forestGreen,
                          )
                        : null,
                    onTap: () {
                      vm.updatePrakriti(dosha);
                      Navigator.pop(sheetContext);
                    },
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    return ChangeNotifierProvider.value(
      value: _viewModel,
      child: ZemyoraBackground(
        child: Consumer<WellnessViewModel>(
          builder: (context, vm, _) {
            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.fromLTRB(
                20.w,
                topPadding + 16.h,
                20.w,
                112.h,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Ayurveda Wellness',
                    style: TextStyle(
                      fontSize: 24.sp,
                      fontWeight: FontWeight.w800,
                      color: ZemyoraColors.headingDark,
                      letterSpacing: -0.4,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    'Your personalised daily Ayurveda rituals',
                    style: TextStyle(
                      fontSize: 13.sp,
                      color: ZemyoraColors.mutedText,
                    ),
                  ),
                  SizedBox(height: 18.h),

                  // Prakriti Dosha Card
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(16.w),
                    decoration: BoxDecoration(
                      color: ZemyoraColors.forestGreen,
                      borderRadius: BorderRadius.circular(22.r),
                      boxShadow: [
                        BoxShadow(
                          color:
                              ZemyoraColors.forestGreen.withValues(alpha: 0.18),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'YOUR PRAKRITI',
                              style: TextStyle(
                                fontSize: 10.sp,
                                fontWeight: FontWeight.w700,
                                color: Colors.white.withValues(alpha: 0.78),
                                letterSpacing: 1.0,
                              ),
                            ),
                            TextButton(
                              onPressed: () =>
                                  _openPrakritiSelector(context, vm),
                              style: TextButton.styleFrom(
                                foregroundColor: const Color(0xFFEFF4E4),
                                minimumSize: const Size(48, 36),
                                padding: EdgeInsets.symmetric(horizontal: 10.w),
                              ),
                              child: Text(
                                'Change',
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        Text(
                          vm.primaryDosha,
                          style: TextStyle(
                            fontSize: 22.sp,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 6.h),
                        Text(
                          vm.prakritiSummary,
                          style: TextStyle(
                            fontSize: 12.5.sp,
                            height: 1.4,
                            color: Colors.white.withValues(alpha: 0.85),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 22.h),

                  // Daily Rituals Header & Progress
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Today's Rituals",
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w700,
                          color: ZemyoraColors.headingDark,
                        ),
                      ),
                      Text(
                        '${vm.completedRitualsCount} of ${vm.rituals.length} done',
                        style: TextStyle(
                          fontSize: 12.5.sp,
                          fontWeight: FontWeight.w600,
                          color: ZemyoraColors.forestGreen,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8.h),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8.r),
                    child: LinearProgressIndicator(
                      value: vm.ritualProgress,
                      minHeight: 7.h,
                      backgroundColor: const Color(0xFFE4EAC8),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        ZemyoraColors.forestGreen,
                      ),
                    ),
                  ),
                  SizedBox(height: 12.h),

                  ...vm.rituals.map(
                    (ritual) => Padding(
                      padding: EdgeInsets.only(bottom: 10.h),
                      child: Material(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16.r),
                        child: InkWell(
                          onTap: () => vm.toggleRitual(ritual.id),
                          borderRadius: BorderRadius.circular(16.r),
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 14.w,
                              vertical: 12.h,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16.r),
                              border: Border.all(
                                color: ritual.isCompleted
                                    ? ZemyoraColors.forestGreen
                                        .withValues(alpha: 0.35)
                                    : const Color(0xFFE7EBE2),
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  ritual.isCompleted
                                      ? Icons.check_circle_rounded
                                      : Icons.radio_button_unchecked_rounded,
                                  color: ritual.isCompleted
                                      ? ZemyoraColors.forestGreen
                                      : ZemyoraColors.mutedText,
                                  size: 24.sp,
                                ),
                                SizedBox(width: 12.w),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        ritual.title,
                                        style: TextStyle(
                                          fontSize: 13.5.sp,
                                          fontWeight: FontWeight.w700,
                                          color: ZemyoraColors.headingDark,
                                          decoration: ritual.isCompleted
                                              ? TextDecoration.lineThrough
                                              : null,
                                        ),
                                      ),
                                      SizedBox(height: 2.h),
                                      Text(
                                        '${ritual.timeOfDay} • ${ritual.benefit}',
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
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 16.h),

                  Text(
                    'Personalised Wellness Plans',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700,
                      color: ZemyoraColors.headingDark,
                    ),
                  ),
                  SizedBox(height: 10.h),

                  ...vm.plans.map(
                    (plan) => Padding(
                      padding: EdgeInsets.only(bottom: 10.h),
                      child: Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(14.w),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18.r),
                          border: Border.all(color: const Color(0xFFE7EBE2)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 9.w,
                                    vertical: 4.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: ZemyoraColors.creamBadge,
                                    borderRadius: BorderRadius.circular(10.r),
                                  ),
                                  child: Text(
                                    plan.focus,
                                    style: TextStyle(
                                      fontSize: 11.sp,
                                      fontWeight: FontWeight.w700,
                                      color: ZemyoraColors.forestGreen,
                                    ),
                                  ),
                                ),
                                Text(
                                  plan.duration,
                                  style: TextStyle(
                                    fontSize: 11.5.sp,
                                    fontWeight: FontWeight.w600,
                                    color: ZemyoraColors.mutedText,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 8.h),
                            Text(
                              plan.title,
                              style: TextStyle(
                                fontSize: 14.5.sp,
                                fontWeight: FontWeight.w700,
                                color: ZemyoraColors.headingDark,
                              ),
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              plan.summary,
                              style: TextStyle(
                                fontSize: 12.sp,
                                height: 1.4,
                                color: ZemyoraColors.mutedText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
