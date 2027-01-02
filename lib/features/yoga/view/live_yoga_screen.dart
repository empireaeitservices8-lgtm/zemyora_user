import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/yoga/model/yoga_booking_models.dart';
import 'package:zemyora/features/yoga/repo/yoga_repo.dart';
import 'package:zemyora/features/yoga/view/my_yoga_classes_screen.dart';
import 'package:zemyora/features/yoga/view/yoga_class_details_screen.dart';
import 'package:zemyora/utils/api_helper.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_loader.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

/// UI screen for Live Yoga Screen in the Yoga feature.
/// Uses APIs: GET /api/v1/yoga/live-sessions/?level={beginner|intermediate|advanced}.
class LiveYogaScreen extends StatefulWidget {
  static const String routeName = '/live-yoga';

  const LiveYogaScreen({super.key});

  @override
  State<LiveYogaScreen> createState() => _LiveYogaScreenState();
}

class _LiveYogaScreenState extends State<LiveYogaScreen> {
  final YogaRepo _repo = YogaRepo();
  String _selectedLevel = 'All';
  String _query = '';
  List<YogaLiveClassItem> _sessions = [];
  bool _isLoading = true;
  String? _errorMessage;

  final List<String> _levels = const [
    'All',
    'Beginner',
    'Intermediate',
    'Advanced',
  ];

  @override
  void initState() {
    super.initState();
    _loadSessions();
  }

  /// Loads live yoga sessions from GET /api/v1/yoga/live-sessions/.
  Future<void> _loadSessions({String? level}) async {
    final targetLevel = level ?? _selectedLevel;
    setState(() {
      _selectedLevel = targetLevel;
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final fetched = await _repo.getLiveSessions(
        level: targetLevel == 'All' ? null : targetLevel,
      );
      if (!mounted) return;
      setState(() => _sessions = fetched);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = ApiHelper.extractError(
          e,
          fallback: 'Unable to load live yoga classes.',
        );
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final q = _query.trim().toLowerCase();
    final classes = _sessions.where((c) {
      return q.isEmpty ||
          c.title.toLowerCase().contains(q) ||
          c.instructor.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      body: ZemyoraLoadingOverlay(
        isLoading: _isLoading,
        child: ZemyoraBackground(
          child: SafeArea(
            child: Column(
              children: [
                const ZemyoraPageHeader(title: 'Live yoga'),
                Expanded(
                  child: RefreshIndicator(
                    color: ZemyoraColors.forestGreen,
                    onRefresh: _loadSessions,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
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
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: ZemyoraColors.headingDark,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Search classes or instructors',
                            hintStyle: TextStyle(
                              fontSize: 13.5.sp,
                              color: ZemyoraColors.mutedText,
                            ),
                            prefixIcon: const Icon(
                              Icons.search_rounded,
                              color: ZemyoraColors.mutedText,
                            ),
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
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16.r),
                              borderSide: const BorderSide(
                                color: ZemyoraColors.forestGreen,
                              ),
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
                                  checkmarkColor: Colors.white,
                                  labelStyle: TextStyle(
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.w700,
                                    color: selected
                                        ? Colors.white
                                        : ZemyoraColors.bodyDark,
                                  ),
                                  onSelected: (_) {
                                    if (_selectedLevel != level) {
                                      _loadSessions(level: level);
                                    }
                                  },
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
                              Navigator.of(context).pushReplacementNamed(
                                MyYogaClassesScreen.routeName,
                              );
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
                        if (_errorMessage != null && _sessions.isEmpty)
                          ZemyoraCard(
                            child: Column(
                              children: [
                                Text(
                                  _errorMessage!,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 13.sp,
                                    color: ZemyoraColors.headingDark,
                                  ),
                                ),
                                SizedBox(height: 8.h),
                                TextButton(
                                  onPressed: _loadSessions,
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
                        else if (!_isLoading && classes.isEmpty)
                          ZemyoraCard(
                            padding: EdgeInsets.symmetric(
                              horizontal: 18.w,
                              vertical: 28.h,
                            ),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.self_improvement_rounded,
                                  size: 34.sp,
                                  color: ZemyoraColors.mutedText,
                                ),
                                SizedBox(height: 8.h),
                                Text(
                                  'No live classes found',
                                  style: TextStyle(
                                    fontSize: 14.5.sp,
                                    fontWeight: FontWeight.w700,
                                    color: ZemyoraColors.headingDark,
                                  ),
                                ),
                                SizedBox(height: 4.h),
                                Text(
                                  'Try another level or check back soon.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    color: ZemyoraColors.mutedText,
                                  ),
                                ),
                              ],
                            ),
                          )
                        else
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
                                            borderRadius:
                                                BorderRadius.circular(14.r),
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
                                                  color:
                                                      ZemyoraColors.headingDark,
                                                ),
                                              ),
                                              SizedBox(height: 2.h),
                                              Text(
                                                'with ${item.instructor}',
                                                style: TextStyle(
                                                  fontSize: 12.sp,
                                                  color:
                                                      ZemyoraColors.mutedText,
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
                                          item.isBooked
                                              ? 'Booked'
                                              : '₹${item.feeInr}',
                                          style: TextStyle(
                                            fontSize: 14.sp,
                                            fontWeight: FontWeight.w800,
                                            color: ZemyoraColors.headingDark,
                                          ),
                                        ),
                                        ElevatedButton(
                                          onPressed: () {
                                            if (item.isBooked) {
                                              Navigator.of(context)
                                                  .pushReplacementNamed(
                                                MyYogaClassesScreen.routeName,
                                              );
                                            } else {
                                              Navigator.of(context).pushNamed(
                                                YogaClassDetailsScreen
                                                    .routeName,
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
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
