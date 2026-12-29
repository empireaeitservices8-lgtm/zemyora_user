import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora/features/yoga/view/live_yoga_screen.dart';
import 'package:zemyora/features/yoga/view/recorded_yoga_classes_screen.dart';
import 'package:zemyora/features/yoga/view_model/yoga_view_model.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';

/// UI screen for Yoga Screen in the Yoga feature.
class YogaScreen extends StatefulWidget {
  const YogaScreen({super.key});

  @override
  State<YogaScreen> createState() => _YogaScreenState();
}

class _YogaScreenState extends State<YogaScreen> {
  late final YogaViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = YogaViewModel();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  /// Performs open session details action.
  void _openSessionDetails(BuildContext context, YogaSessionItem session) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFFFAF9F4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20.w,
            14.h,
            20.w,
            MediaQuery.of(sheetContext).padding.bottom + 20.h,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: ZemyoraColors.inactiveDot,
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
              ),
              SizedBox(height: 16.h),
              Wrap(
                spacing: 8.w,
                runSpacing: 6.h,
                children: [
                  _BadgePill(
                    label: session.isLive ? 'LIVE CLASS' : session.category,
                    background: session.isLive
                        ? ZemyoraColors.forestGreen
                        : const Color(0xFFE9EEDF),
                    foreground: session.isLive
                        ? Colors.white
                        : ZemyoraColors.forestGreen,
                  ),
                  _BadgePill(
                    label: session.doshaTag,
                    background: ZemyoraColors.creamBadge,
                    foreground: ZemyoraColors.bodyDark,
                  ),
                ],
              ),
              SizedBox(height: 12.h),
              Text(
                session.title,
                style: TextStyle(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w800,
                  color: ZemyoraColors.headingDark,
                ),
              ),
              SizedBox(height: 6.h),
              Text(
                '${session.instructor} • ${session.durationLabel} • ${session.level}',
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w500,
                  color: ZemyoraColors.mutedText,
                ),
              ),
              SizedBox(height: 12.h),
              Text(
                session.description,
                style: TextStyle(
                  fontSize: 13.5.sp,
                  height: 1.45,
                  color: ZemyoraColors.bodyDark,
                ),
              ),
              SizedBox(height: 20.h),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ZemyoraColors.forestGreen,
                    foregroundColor: Colors.white,
                    minimumSize: Size(double.infinity, 48.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14.r),
                    ),
                  ),
                  onPressed: () {
                    Navigator.pop(sheetContext);
                    Navigator.of(context).pushNamed(
                      session.isLive
                          ? LiveYogaScreen.routeName
                          : RecordedYogaClassesScreen.routeName,
                    );
                  },
                  child: Text(
                    session.isLive ? 'Join / Set Reminder' : 'Start Practice',
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w700,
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

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    return ChangeNotifierProvider.value(
      value: _viewModel,
      child: ZemyoraBackground(
        child: Consumer<YogaViewModel>(
          builder: (context, vm, _) {
            final featured = vm.featuredLiveSession;
            final sessions = vm.filteredSessions;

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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Yoga & Meditation',
                            style: TextStyle(
                              fontSize: 24.sp,
                              fontWeight: FontWeight.w800,
                              color: ZemyoraColors.headingDark,
                              letterSpacing: -0.4,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            'Live & recorded mindful movement',
                            style: TextStyle(
                              fontSize: 13.sp,
                              color: ZemyoraColors.mutedText,
                            ),
                          ),
                        ],
                      ),
                      IconButton(
                        tooltip: vm.onlySaved
                            ? 'Show all classes'
                            : 'Show saved classes',
                        onPressed: vm.toggleOnlySaved,
                        style: IconButton.styleFrom(
                          backgroundColor: vm.onlySaved
                              ? ZemyoraColors.forestGreen
                              : Colors.white,
                          minimumSize: const Size(48, 48),
                        ),
                        icon: Icon(
                          vm.onlySaved
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_border_rounded,
                          color: vm.onlySaved
                              ? Colors.white
                              : ZemyoraColors.forestGreen,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 18.h),

                  // Featured Live Session Card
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
                          children: [
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 10.w,
                                vertical: 4.h,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(20.r),
                              ),
                              child: Text(
                                featured.scheduleLabel.toUpperCase(),
                                style: TextStyle(
                                  fontSize: 10.sp,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                  letterSpacing: 0.8,
                                ),
                              ),
                            ),
                            const Spacer(),
                            Text(
                              featured.durationLabel,
                              style: TextStyle(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w600,
                                color: Colors.white.withValues(alpha: 0.85),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 12.h),
                        Text(
                          featured.title,
                          style: TextStyle(
                            fontSize: 19.sp,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            height: 1.2,
                          ),
                        ),
                        SizedBox(height: 6.h),
                        Text(
                          'With ${featured.instructor} • ${featured.doshaTag}',
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: Colors.white.withValues(alpha: 0.82),
                          ),
                        ),
                        SizedBox(height: 14.h),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFEFF4E4),
                            foregroundColor: ZemyoraColors.forestGreen,
                            minimumSize: Size(140.w, 44.h),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20.r),
                            ),
                            elevation: 0,
                          ),
                          onPressed: () =>
                              _openSessionDetails(context, featured),
                          icon: Icon(Icons.play_arrow_rounded, size: 18.sp),
                          label: Text(
                            'Join Live Class',
                            style: TextStyle(
                              fontSize: 12.5.sp,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 18.h),

                  // Category Filter Chips
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    child: Row(
                      children: YogaViewModel.categories.map((category) {
                        final isSelected = vm.selectedCategory == category;
                        return Padding(
                          padding: EdgeInsets.only(right: 8.w),
                          child: ChoiceChip(
                            label: Text(category),
                            selected: isSelected,
                            onSelected: (_) => vm.selectCategory(category),
                            selectedColor: ZemyoraColors.forestGreen,
                            backgroundColor: Colors.white,
                            labelStyle: TextStyle(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w600,
                              color: isSelected
                                  ? Colors.white
                                  : ZemyoraColors.bodyDark,
                            ),
                            side: BorderSide(
                              color: isSelected
                                  ? ZemyoraColors.forestGreen
                                  : ZemyoraColors.inactiveDot,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20.r),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  SizedBox(height: 16.h),

                  Text(
                    'Curated Practices',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700,
                      color: ZemyoraColors.headingDark,
                    ),
                  ),
                  SizedBox(height: 10.h),

                  if (sessions.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(20.w),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18.r),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            Icons.self_improvement_rounded,
                            size: 36.sp,
                            color: ZemyoraColors.mutedText,
                          ),
                          SizedBox(height: 8.h),
                          Text(
                            'No saved classes in this category yet.',
                            style: TextStyle(
                              fontSize: 13.5.sp,
                              fontWeight: FontWeight.w600,
                              color: ZemyoraColors.headingDark,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ...sessions.map(
                      (session) => Padding(
                        padding: EdgeInsets.only(bottom: 12.h),
                        child: _YogaSessionCard(
                          session: session,
                          onTap: () => _openSessionDetails(context, session),
                          onToggleSave: () => vm.toggleSaved(session.id),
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

class _YogaSessionCard extends StatelessWidget {
  final YogaSessionItem session;
  final VoidCallback onTap;
  final VoidCallback onToggleSave;

  const _YogaSessionCard({
    required this.session,
    required this.onTap,
    required this.onToggleSave,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18.r),
        child: Container(
          padding: EdgeInsets.all(14.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18.r),
            border: Border.all(
              color: const Color(0xFFE7EBE2),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 52.w,
                height: 52.w,
                decoration: BoxDecoration(
                  color: ZemyoraColors.creamBadge,
                  borderRadius: BorderRadius.circular(14.r),
                ),
                child: Icon(
                  Icons.self_improvement_rounded,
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
                      session.title,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                        color: ZemyoraColors.headingDark,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      '${session.instructor} • ${session.durationLabel}',
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: ZemyoraColors.mutedText,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Wrap(
                      spacing: 6.w,
                      runSpacing: 4.h,
                      children: [
                        _BadgePill(
                          label: session.level,
                          background: const Color(0xFFF2F5EB),
                          foreground: ZemyoraColors.forestGreen,
                        ),
                        _BadgePill(
                          label: session.doshaTag,
                          background: const Color(0xFFF5F6F2),
                          foreground: ZemyoraColors.bodyDark,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: session.isSaved ? 'Remove bookmark' : 'Save class',
                onPressed: onToggleSave,
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                icon: Icon(
                  session.isSaved
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  color: ZemyoraColors.forestGreen,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BadgePill extends StatelessWidget {
  final String label;
  final Color background;
  final Color foreground;

  const _BadgePill({
    required this.label,
    required this.background,
    required this.foreground,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10.5.sp,
          fontWeight: FontWeight.w600,
          color: foreground,
        ),
      ),
    );
  }
}
