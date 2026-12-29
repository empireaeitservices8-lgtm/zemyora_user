import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/yoga/model/yoga_booking_models.dart';
import 'package:zemyora/features/yoga/view/my_yoga_classes_screen.dart';
import 'package:zemyora/features/yoga/view/yoga_class_details_screen.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

/// UI screen for Live Yoga Screen in the Yoga feature.
class LiveYogaScreen extends StatefulWidget {
  static const String routeName = '/live-yoga';

  const LiveYogaScreen({super.key});

  @override
  State<LiveYogaScreen> createState() => _LiveYogaScreenState();
}

class _LiveYogaScreenState extends State<LiveYogaScreen> {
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
    final classes = YogaLiveClassItem.defaults.where((c) {
      final matchesLevel =
          _selectedLevel == 'All' || c.level == _selectedLevel;
      final q = _query.trim().toLowerCase();
      final matchesQuery = q.isEmpty ||
          c.title.toLowerCase().contains(q) ||
          c.instructor.toLowerCase().contains(q);
      return matchesLevel && matchesQuery;
    }).toList();

    return Scaffold(
      body: ZemyoraBackground(
        child: SafeArea(
          child: Column(
            children: [
              const ZemyoraPageHeader(title: 'Live yoga'),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 24.h),
                  children: [
                    Text(
                      'Find your next class',
                      style: TextStyle(
                        fontSize: 22.sp,
                        fontWeight: FontWeight.w800,
                        color: ZemyoraColors.headingDark,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      'Practice live with a guided instructor.',
                      style: TextStyle(
                        fontSize: 13.sp,
                        color: ZemyoraColors.mutedText,
                      ),
                    ),
                    SizedBox(height: 14.h),
                    TextField(
                      onChanged: (v) => setState(() => _query = v),
                      decoration: InputDecoration(
                        hintText: 'Search classes or instructors',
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
                    ZemyoraSectionTitle(
                      title: 'Upcoming live classes',
                      trailing: TextButton(
                        onPressed: () {
                          Navigator.of(context)
                              .pushNamed(MyYogaClassesScreen.routeName);
                        },
                        child: Text(
                          'My classes',
                          style: TextStyle(
                            fontSize: 12.5.sp,
                            fontWeight: FontWeight.w700,
                            color: ZemyoraColors.forestGreen,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 8.h),
                    ...classes.map(
                      (item) => Padding(
                        padding: EdgeInsets.only(bottom: 12.h),
                        child: ZemyoraCard(
                          onTap: () {
                            Navigator.of(context).pushNamed(
                              YogaClassDetailsScreen.routeName,
                              arguments: item,
                            );
                          },
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 56.w,
                                    height: 56.w,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFE9EEDF),
                                      borderRadius: BorderRadius.circular(14.r),
                                    ),
                                    child: Icon(
                                      Icons.self_improvement_rounded,
                                      color: ZemyoraColors.forestGreen,
                                      size: 28.sp,
                                    ),
                                  ),
                                  SizedBox(width: 12.w),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.title,
                                          style: TextStyle(
                                            fontSize: 15.sp,
                                            fontWeight: FontWeight.w700,
                                            color: ZemyoraColors.headingDark,
                                          ),
                                        ),
                                        SizedBox(height: 2.h),
                                        Text(
                                          'with ${item.instructor}',
                                          style: TextStyle(
                                            fontSize: 12.sp,
                                            color: ZemyoraColors.mutedText,
                                          ),
                                        ),
                                        SizedBox(height: 4.h),
                                        Text(
                                          '${item.dateLabel} • ${item.timeLabel} • ${item.durationLabel}',
                                          style: TextStyle(
                                            fontSize: 11.5.sp,
                                            color: ZemyoraColors.bodyDark,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 12.h),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    item.isBooked ? 'Booked' : '₹${item.feeInr}',
                                    style: TextStyle(
                                      fontSize: 14.sp,
                                      fontWeight: FontWeight.w800,
                                      color: ZemyoraColors.headingDark,
                                    ),
                                  ),
                                  ElevatedButton(
                                    onPressed: () {
                                      if (item.isBooked) {
                                        Navigator.of(context).pushNamed(
                                          MyYogaClassesScreen.routeName,
                                        );
                                      } else {
                                        Navigator.of(context).pushNamed(
                                          YogaClassDetailsScreen.routeName,
                                          arguments: item,
                                        );
                                      }
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: item.isBooked
                                          ? const Color(0xFFE9EEDF)
                                          : ZemyoraColors.forestGreen,
                                      foregroundColor: item.isBooked
                                          ? ZemyoraColors.forestGreen
                                          : Colors.white,
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(20.r),
                                      ),
                                    ),
                                    child: Text(
                                      item.isBooked
                                          ? 'My booking'
                                          : 'View class',
                                      style: TextStyle(
                                        fontSize: 12.sp,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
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
      ),
    );
  }
}
