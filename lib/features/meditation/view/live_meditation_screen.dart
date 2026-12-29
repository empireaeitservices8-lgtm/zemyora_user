import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/meditation/model/meditation_models.dart';
import 'package:zemyora/features/meditation/view/meditation_session_details_screen.dart';
import 'package:zemyora/features/meditation/view/my_meditation_sessions_screen.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

/// UI screen for Live Meditation Screen in the Meditation feature.
class LiveMeditationScreen extends StatefulWidget {
  static const String routeName = '/live-meditation';

  const LiveMeditationScreen({super.key});

  @override
  State<LiveMeditationScreen> createState() => _LiveMeditationScreenState();
}

class _LiveMeditationScreenState extends State<LiveMeditationScreen> {
  String _selectedLevel = 'All';
  String _query = '';
  final List<String> _levels = const [
    'All',
    'Beginner',
    'Intermediate',
    'Advanced',
  ];

  @override
  Widget build(BuildContext context) {
    final sessions = MeditationLiveSessionItem.defaults.where((s) {
      final matchesLevel =
          _selectedLevel == 'All' || s.level == _selectedLevel;
      final q = _query.trim().toLowerCase();
      final matchesQuery = q.isEmpty ||
          s.title.toLowerCase().contains(q) ||
          s.instructor.toLowerCase().contains(q);
      return matchesLevel && matchesQuery;
    }).toList();

    return Scaffold(
      body: ZemyoraBackground(
        child: SafeArea(
          child: Column(
            children: [
              const ZemyoraPageHeader(title: 'Live meditation'),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 24.h),
                  children: [
                    Text(
                      'Find a guided session',
                      style: TextStyle(
                        fontSize: 22.sp,
                        fontWeight: FontWeight.w800,
                        color: ZemyoraColors.headingDark,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      'Join a meditation session live online.',
                      style: TextStyle(
                        fontSize: 13.sp,
                        color: ZemyoraColors.mutedText,
                      ),
                    ),
                    SizedBox(height: 14.h),
                    TextField(
                      onChanged: (v) => setState(() => _query = v),
                      decoration: InputDecoration(
                        hintText: 'Search sessions or instructors',
                        prefixIcon: const Icon(Icons.search_rounded),
                        filled: true,
                        fillColor: Colors.white.withValues(alpha: 0.9),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16.r),
                          borderSide:
                              const BorderSide(color: Color(0xFFE3E8DC)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16.r),
                          borderSide:
                              const BorderSide(color: Color(0xFFE3E8DC)),
                        ),
                      ),
                    ),
                    SizedBox(height: 12.h),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: _levels.map((level) {
                          final selected = _selectedLevel == level;
                          return Padding(
                            padding: EdgeInsets.only(right: 8.w),
                            child: ChoiceChip(
                              label: Text(level),
                              selected: selected,
                              selectedColor: ZemyoraColors.forestGreen,
                              backgroundColor: Colors.white,
                              labelStyle: TextStyle(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w700,
                                color: selected
                                    ? Colors.white
                                    : ZemyoraColors.bodyDark,
                              ),
                              onSelected: (_) =>
                                  setState(() => _selectedLevel = level),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    SizedBox(height: 16.h),
                    const ZemyoraSectionTitle(title: 'Upcoming sessions'),
                    SizedBox(height: 8.h),
                    ...sessions.map(
                      (s) => Padding(
                        padding: EdgeInsets.only(bottom: 12.h),
                        child: ZemyoraCard(
                          onTap: () {
                            Navigator.of(context).pushNamed(
                              MeditationSessionDetailsScreen.routeName,
                              arguments: s,
                            );
                          },
                          child: Row(
                            children: [
                              Container(
                                width: 54.w,
                                height: 54.w,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE9EEDF),
                                  borderRadius: BorderRadius.circular(14.r),
                                ),
                                child: Icon(
                                  Icons.spa_rounded,
                                  color: ZemyoraColors.forestGreen,
                                  size: 26.sp,
                                ),
                              ),
                              SizedBox(width: 12.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      s.title,
                                      style: TextStyle(
                                        fontSize: 15.sp,
                                        fontWeight: FontWeight.w700,
                                        color: ZemyoraColors.headingDark,
                                      ),
                                    ),
                                    Text(
                                      '${s.instructor} • ${s.durationLabel}',
                                      style: TextStyle(
                                        fontSize: 12.sp,
                                        color: ZemyoraColors.mutedText,
                                      ),
                                    ),
                                    Text(
                                      '${s.dateLabel} • ${s.timeLabel}',
                                      style: TextStyle(
                                        fontSize: 11.5.sp,
                                        fontWeight: FontWeight.w600,
                                        color: ZemyoraColors.bodyDark,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                '₹${s.feeInr}',
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w800,
                                  color: ZemyoraColors.forestGreen,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 8.h),
                    ZemyoraCard(
                      onTap: () {
                        Navigator.of(context)
                            .pushNamed(MyMeditationSessionsScreen.routeName);
                      },
                      child: Row(
                        children: [
                          Icon(
                            Icons.calendar_today_outlined,
                            color: ZemyoraColors.forestGreen,
                            size: 20.sp,
                          ),
                          SizedBox(width: 10.w),
                          const Expanded(
                            child: Text(
                              'View my meditation sessions',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: ZemyoraColors.headingDark,
                              ),
                            ),
                          ),
                          const Icon(Icons.chevron_right_rounded),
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
    );
  }
}
