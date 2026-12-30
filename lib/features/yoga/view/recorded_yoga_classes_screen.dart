import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/yoga/model/yoga_booking_models.dart';
import 'package:zemyora/features/yoga/repo/yoga_repo.dart';
import 'package:zemyora/features/yoga/view/yoga_recording_details_screen.dart';
import 'package:zemyora/utils/api_helper.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_loader.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

/// UI screen for Recorded Yoga Classes Screen in the Yoga feature.
/// Uses APIs: GET /api/v1/yoga/videos/?level={all|beginner|intermediate|advanced}.
class RecordedYogaClassesScreen extends StatefulWidget {
  static const String routeName = '/recorded-yoga-classes';

  const RecordedYogaClassesScreen({super.key});

  @override
  State<RecordedYogaClassesScreen> createState() =>
      _RecordedYogaClassesScreenState();
}

class _RecordedYogaClassesScreenState extends State<RecordedYogaClassesScreen> {
  final YogaRepo _repo = YogaRepo();
  final TextEditingController _searchController = TextEditingController();

  String _selectedLevel = 'All';
  String _query = '';
  bool _isLoading = true;
  String? _errorMessage;
  List<YogaRecordedClassItem> _recordings = [];

  final List<String> _levels = const [
    'All',
    'Beginner',
    'Intermediate',
    'Advanced',
  ];

  @override
  void initState() {
    super.initState();
    _loadRecordings();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Fetches recorded yoga videos for the selected level via GET /api/v1/yoga/videos/.
  Future<void> _loadRecordings() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final list = await _repo.getRecordedVideos(
        level: _selectedLevel.toLowerCase(),
      );
      if (!mounted) return;
      setState(() => _recordings = list);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = ApiHelper.extractError(
          e,
          fallback: 'Unable to load recorded classes.',
        );
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final q = _query.trim().toLowerCase();
    final recordings = _recordings.where((r) {
      if (q.isEmpty) return true;
      return r.title.toLowerCase().contains(q) ||
          r.instructor.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      body: ZemyoraLoadingOverlay(
        isLoading: _isLoading,
        child: ZemyoraBackground(
          child: SafeArea(
            child: Column(
              children: [
                const ZemyoraPageHeader(title: 'Recorded classes'),
                Expanded(
                  child: RefreshIndicator(
                    color: ZemyoraColors.forestGreen,
                    onRefresh: _loadRecordings,
                    child: ListView(
                      padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 24.h),
                      children: [
                        Text(
                          'Practice at your own pace',
                          style: TextStyle(
                            fontSize: 22.sp,
                            fontWeight: FontWeight.w800,
                            color: ZemyoraColors.headingDark,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          'Replay guided yoga whenever it suits you.',
                          style: TextStyle(
                            fontSize: 13.sp,
                            color: ZemyoraColors.mutedText,
                          ),
                        ),
                        SizedBox(height: 14.h),
                        TextField(
                          controller: _searchController,
                          onChanged: (v) => setState(() => _query = v),
                          style: TextStyle(
                            color: ZemyoraColors.headingDark,
                            fontSize: 14.sp,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Search recordings',
                            hintStyle: TextStyle(
                              color: ZemyoraColors.mutedText,
                              fontSize: 14.sp,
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
                                      setState(() => _selectedLevel = level);
                                      _loadRecordings();
                                    }
                                  },
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        SizedBox(height: 16.h),
                        if (_errorMessage != null && _recordings.isEmpty)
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
                                SizedBox(height: 10.h),
                                ZemyoraPrimaryButton(
                                  label: 'Retry',
                                  showArrow: false,
                                  onPressed: _loadRecordings,
                                ),
                              ],
                            ),
                          )
                        else if (!_isLoading && recordings.isEmpty)
                          Padding(
                            padding: EdgeInsets.symmetric(vertical: 40.h),
                            child: Column(
                              children: [
                                const ZemyoraSuccessIconBadge(
                                  icon: Icons.search_off_rounded,
                                ),
                                SizedBox(height: 14.h),
                                Text(
                                  'No recordings found',
                                  style: TextStyle(
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.w700,
                                    color: ZemyoraColors.headingDark,
                                  ),
                                ),
                                SizedBox(height: 12.h),
                                ZemyoraPrimaryButton(
                                  label: 'Clear search',
                                  showArrow: false,
                                  onPressed: () {
                                    _searchController.clear();
                                    final levelChanged =
                                        _selectedLevel != 'All';
                                    setState(() {
                                      _query = '';
                                      _selectedLevel = 'All';
                                    });
                                    if (levelChanged) _loadRecordings();
                                  },
                                ),
                              ],
                            ),
                          )
                        else ...[
                          ZemyoraSectionTitle(
                            title: 'Explore recordings',
                            trailing: Text(
                              '${recordings.length} recordings',
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: ZemyoraColors.mutedText,
                              ),
                            ),
                          ),
                          SizedBox(height: 10.h),
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: recordings.length,
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              mainAxisSpacing: 12.h,
                              crossAxisSpacing: 12.w,
                              childAspectRatio: 0.78,
                            ),
                            itemBuilder: (context, index) {
                              final r = recordings[index];
                              return ZemyoraCard(
                                padding: EdgeInsets.all(12.w),
                                onTap: () {
                                  Navigator.of(context).pushNamed(
                                    YogaRecordingDetailsScreen.routeName,
                                    arguments: r,
                                  );
                                },
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: ClipRRect(
                                        borderRadius:
                                            BorderRadius.circular(14.r),
                                        child: Stack(
                                          fit: StackFit.expand,
                                          children: [
                                            Container(
                                              decoration: const BoxDecoration(
                                                gradient: LinearGradient(
                                                  colors: [
                                                    Color(0xFF56765F),
                                                    Color(0xFF8AA88D),
                                                  ],
                                                ),
                                              ),
                                            ),
                                            if (r.thumbnailUrl.isNotEmpty)
                                              Image.network(
                                                r.thumbnailUrl,
                                                fit: BoxFit.cover,
                                                errorBuilder: (_, __, ___) =>
                                                    const SizedBox.shrink(),
                                              ),
                                            Center(
                                              child: Icon(
                                                Icons.play_circle_fill_rounded,
                                                color: Colors.white,
                                                size: 36.sp,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    SizedBox(height: 10.h),
                                    Text(
                                      r.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 13.5.sp,
                                        fontWeight: FontWeight.w700,
                                        color: ZemyoraColors.headingDark,
                                      ),
                                    ),
                                    Text(
                                      '${r.instructor} • ${r.durationLabel}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 11.sp,
                                        color: ZemyoraColors.mutedText,
                                      ),
                                    ),
                                    SizedBox(height: 6.h),
                                    ZemyoraStatusPill(label: r.level),
                                  ],
                                ),
                              );
                            },
                          ),
                        ],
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
