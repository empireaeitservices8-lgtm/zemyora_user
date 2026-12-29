import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/my_appointments/view/treatment_plan_screen.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

/// UI screen for Personalised Diet Plan Screen in the Wellness & Prakriti feature.
class PersonalisedDietPlanScreen extends StatelessWidget {
  static const String routeName = '/personalised-diet-plan';

  const PersonalisedDietPlanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final meals = const [
      {'meal': 'Breakfast', 'items': 'Idli, sambar and fruit', 'time': '8:00 AM'},
      {'meal': 'Lunch', 'items': 'Rice, dal and vegetables', 'time': '1:00 PM'},
      {
        'meal': 'Evening snack',
        'items': 'Fruit and yoghurt',
        'time': '4:30 PM',
      },
      {
        'meal': 'Dinner',
        'items': 'Chapati, dal and vegetables',
        'time': '7:30 PM',
      },
    ];

    return Scaffold(
      body: ZemyoraBackground(
        child: SafeArea(
          child: Column(
            children: [
              const ZemyoraPageHeader(title: 'Personalised diet plan'),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 24.h),
                  children: [
                    Text(
                      'Your meal plan',
                      style: TextStyle(
                        fontSize: 22.sp,
                        fontWeight: FontWeight.w800,
                        color: ZemyoraColors.headingDark,
                      ),
                    ),
                    SizedBox(height: 12.h),
                    const ZemyoraCard(
                      child: Row(
                        children: [
                          Icon(
                            Icons.restaurant_menu_rounded,
                            color: ZemyoraColors.forestGreen,
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Sample daily menu',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: ZemyoraColors.headingDark,
                                  ),
                                ),
                                Text(
                                  'Prepared for your Vata-Pitta balance',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: ZemyoraColors.mutedText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 16.h),
                    const ZemyoraSectionTitle(title: "Today's meals"),
                    SizedBox(height: 8.h),
                    ...meals.map(
                      (m) => Padding(
                        padding: EdgeInsets.only(bottom: 10.h),
                        child: ZemyoraCard(
                          child: Row(
                            children: [
                              Container(
                                width: 42.w,
                                height: 42.w,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE9EEDF),
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                                child: const Icon(
                                  Icons.eco_outlined,
                                  color: ZemyoraColors.forestGreen,
                                ),
                              ),
                              SizedBox(width: 12.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      m['meal']!,
                                      style: TextStyle(
                                        fontSize: 14.5.sp,
                                        fontWeight: FontWeight.w700,
                                        color: ZemyoraColors.headingDark,
                                      ),
                                    ),
                                    Text(
                                      m['items']!,
                                      style: TextStyle(
                                        fontSize: 12.sp,
                                        color: ZemyoraColors.mutedText,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                m['time']!,
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w700,
                                  color: ZemyoraColors.forestGreen,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 20.h),
                child: ZemyoraPrimaryButton(
                  label: 'View treatment plan',
                  onPressed: () {
                    Navigator.of(context)
                        .pushNamed(TreatmentPlanScreen.routeName);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
