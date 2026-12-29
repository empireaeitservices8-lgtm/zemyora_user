import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/wellness/view/daily_practice_screen.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

/// UI screen for Daily Routine Screen in the Wellness & Prakriti feature.
class DailyRoutineScreen extends StatefulWidget {
  static const String routeName = '/daily-routine';

  const DailyRoutineScreen({super.key});

  @override
  State<DailyRoutineScreen> createState() => _DailyRoutineScreenState();
}

class _DailyRoutineScreenState extends State<DailyRoutineScreen> {
  final List<Map<String, dynamic>> _habits = [
    {
      'title': 'Morning routine',
      'subtitle': 'Warm water & tongue scraping',
      'done': true,
    },
    {
      'title': 'Mindful movement',
      'subtitle': '20 min gentle yoga or walk',
      'done': false,
    },
    {
      'title': 'Meal routine',
      'subtitle': 'Warm, freshly cooked lunch',
      'done': false,
    },
    {
      'title': 'Evening routine',
      'subtitle': 'Screen-free wind down by 9:30 PM',
      'done': false,
    },
  ];

  @override
  Widget build(BuildContext context) {
    final completed = _habits.where((h) => h['done'] == true).length;

    return Scaffold(
      body: ZemyoraBackground(
        child: SafeArea(
          child: Column(
            children: [
              const ZemyoraPageHeader(title: 'Daily routine'),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 24.h),
                  children: [
                    Text(
                      'Your daily habits',
                      style: TextStyle(
                        fontSize: 22.sp,
                        fontWeight: FontWeight.w800,
                        color: ZemyoraColors.headingDark,
                      ),
                    ),
                    SizedBox(height: 12.h),
                    ZemyoraCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Today's routine",
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                '$completed of ${_habits.length} done',
                                style: TextStyle(
                                  fontSize: 12.5.sp,
                                  fontWeight: FontWeight.w700,
                                  color: ZemyoraColors.forestGreen,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 8.h),
                          LinearProgressIndicator(
                            value: completed / _habits.length,
                            minHeight: 6.h,
                            backgroundColor: const Color(0xFFE3E8DC),
                            color: ZemyoraColors.forestGreen,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 16.h),
                    const ZemyoraSectionTitle(title: 'Lifestyle checklist'),
                    SizedBox(height: 8.h),
                    ...List.generate(_habits.length, (i) {
                      final h = _habits[i];
                      final done = h['done'] as bool;
                      return Padding(
                        padding: EdgeInsets.only(bottom: 10.h),
                        child: ZemyoraCard(
                          onTap: () =>
                              setState(() => _habits[i]['done'] = !done),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      h['title'] as String,
                                      style: TextStyle(
                                        fontSize: 14.5.sp,
                                        fontWeight: FontWeight.w700,
                                        color: ZemyoraColors.headingDark,
                                      ),
                                    ),
                                    Text(
                                      h['subtitle'] as String,
                                      style: TextStyle(
                                        fontSize: 12.sp,
                                        color: ZemyoraColors.mutedText,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Checkbox(
                                value: done,
                                activeColor: ZemyoraColors.forestGreen,
                                onChanged: (v) => setState(
                                  () => _habits[i]['done'] = v ?? false,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 20.h),
                child: ZemyoraPrimaryButton(
                  label: 'View yoga schedule',
                  onPressed: () {
                    Navigator.of(context)
                        .pushNamed(DailyPracticeScreen.routeName);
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
