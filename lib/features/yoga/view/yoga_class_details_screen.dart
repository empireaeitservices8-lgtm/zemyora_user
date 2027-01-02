import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/yoga/model/yoga_booking_models.dart';
import 'package:zemyora/features/yoga/repo/yoga_repo.dart';
import 'package:zemyora/features/yoga/view/book_yoga_class_screen.dart';
import 'package:zemyora/features/yoga/view/instructor_profile_screen.dart';
import 'package:zemyora/utils/api_helper.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_loader.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

/// UI screen for Yoga Class Details Screen in the Yoga feature.
/// Uses APIs: GET /api/v1/yoga/live-sessions/{id}/.
class YogaClassDetailsScreen extends StatefulWidget {
  static const String routeName = '/yoga-class-details';

  final YogaLiveClassItem yogaClass;

  const YogaClassDetailsScreen({
    super.key,
    required this.yogaClass,
  });

  @override
  State<YogaClassDetailsScreen> createState() => _YogaClassDetailsScreenState();
}

class _YogaClassDetailsScreenState extends State<YogaClassDetailsScreen> {
  final YogaRepo _repo = YogaRepo();
  late YogaLiveClassItem _yogaClass;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _yogaClass = widget.yogaClass;
    if (int.tryParse(_yogaClass.id) != null) {
      _loadDetail();
    }
  }

  /// Loads live yoga class details from GET /api/v1/yoga/live-sessions/{id}/.
  Future<void> _loadDetail() async {
    if (int.tryParse(_yogaClass.id) == null) return;
    setState(() => _isLoading = true);
    try {
      final fetched = await _repo.getLiveSessionDetail(_yogaClass.id);
      if (!mounted) return;
      setState(() => _yogaClass = fetched);
    } catch (e) {
      if (!mounted) return;
      final msg = ApiHelper.extractError(
        e,
        fallback: 'Unable to load class details.',
      );
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(duration: const Duration(seconds: 1), 
            backgroundColor: const Color(0xFF9E2A2B),
            content: Text(
              msg,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final yogaClass = _yogaClass;

    return Scaffold(
      body: ZemyoraLoadingOverlay(
        isLoading: _isLoading,
        child: ZemyoraBackground(
          child: SafeArea(
            child: Column(
              children: [
                const ZemyoraPageHeader(title: 'Class details'),
                Expanded(
                  child: RefreshIndicator(
                    color: ZemyoraColors.forestGreen,
                    onRefresh: _loadDetail,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 24.h),
                  children: [
                    Container(
                      height: 185.h,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(22.r),
                        gradient: const LinearGradient(
                          colors: [Color(0xFF4B6D56), Color(0xFF83A486)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      padding: EdgeInsets.all(16.w),
                      child: Stack(
                        children: [
                          const Positioned(
                            top: 0,
                            left: 0,
                            child: ZemyoraStatusPill(label: 'Live group'),
                          ),
                          Center(
                            child: Icon(
                              Icons.self_improvement_rounded,
                              size: 72.sp,
                              color: Colors.white.withValues(alpha: 0.9),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 16.h),
                    Text(
                      yogaClass.title,
                      style: TextStyle(
                        fontSize: 22.sp,
                        fontWeight: FontWeight.w800,
                        color: ZemyoraColors.headingDark,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      '${yogaClass.durationLabel} • ${yogaClass.level} • Live online',
                      style: TextStyle(
                        fontSize: 13.sp,
                        color: ZemyoraColors.mutedText,
                      ),
                    ),
                    SizedBox(height: 14.h),
                    ZemyoraCard(
                      onTap: () {
                        Navigator.of(context).pushNamed(
                          InstructorProfileScreen.routeName,
                          arguments: yogaClass.instructor,
                        );
                      },
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 22.r,
                            backgroundColor: const Color(0xFFE9EEDF),
                            child: Icon(
                              Icons.person_rounded,
                              color: ZemyoraColors.forestGreen,
                              size: 22.sp,
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  yogaClass.instructor,
                                  style: TextStyle(
                                    fontSize: 14.5.sp,
                                    fontWeight: FontWeight.w700,
                                    color: ZemyoraColors.headingDark,
                                  ),
                                ),
                                Text(
                                  'Yoga instructor',
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    color: ZemyoraColors.mutedText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const ZemyoraStatusPill(label: 'Profile'),
                        ],
                      ),
                    ),
                    SizedBox(height: 16.h),
                    const ZemyoraSectionTitle(title: 'About this class'),
                    SizedBox(height: 8.h),
                    Text(
                      yogaClass.description,
                      style: TextStyle(
                        fontSize: 13.5.sp,
                        height: 1.45,
                        color: ZemyoraColors.bodyDark,
                      ),
                    ),
                    SizedBox(height: 16.h),
                    ZemyoraCard(
                      child: Column(
                        children: [
                          ZemyoraInfoRow(
                            label: 'Schedule',
                            value:
                                '${yogaClass.dateLabel} • ${yogaClass.timeLabel}',
                          ),
                          const Divider(color: Color(0xFFE3E8DC)),
                          ZemyoraInfoRow(
                            label: 'Session fee',
                            value: '₹${yogaClass.feeInr}',
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 20.h),
                child: ZemyoraPrimaryButton(
                  label: 'Book class',
                  onPressed: () {
                    Navigator.of(context).pushNamed(
                      BookYogaClassScreen.routeName,
                      arguments: yogaClass,
                    );
                  },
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
