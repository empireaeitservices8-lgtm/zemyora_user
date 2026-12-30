import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/meditation/model/meditation_models.dart';
import 'package:zemyora/features/meditation/repo/meditation_repo.dart';
import 'package:zemyora/features/meditation/view/meditation_recording_details_screen.dart';
import 'package:zemyora/utils/api_helper.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_loader.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

/// UI screen for Recorded Meditation Screen in the Meditation feature.
/// Uses APIs: GET /api/v1/yoga/videos/?category=MEDITATION.
class RecordedMeditationScreen extends StatefulWidget {
  static const String routeName = '/recorded-meditation';

  const RecordedMeditationScreen({super.key});

  @override
  State<RecordedMeditationScreen> createState() =>
      _RecordedMeditationScreenState();
}

class _RecordedMeditationScreenState extends State<RecordedMeditationScreen> {
  final MeditationRepo _repo = MeditationRepo();

  String _selectedCategory = 'All';
  String _query = '';
  bool _isLoading = true;
  String? _errorMessage;
  List<MeditationRecordedItem> _recordings = [];

  final List<String> _categories = const [
    'All',
    'Calm',
    'Sleep',
    'Mindfulness',
  ];

  @override
  void initState() {
    super.initState();
    _loadRecordings();
  }

  /// Fetches recorded meditation videos via GET /api/v1/yoga/videos/?category=MEDITATION.
  Future<void> _loadRecordings() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final list = await _repo.getRecordedMeditations();
      if (!mounted) return;
      setState(() => _recordings = list);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = ApiHelper.extractError(
          e,
          fallback: 'Unable to load recorded meditations.',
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
      final matchesCategory = _selectedCategory == 'All' ||
          r.category.toLowerCase() == _selectedCategory.toLowerCase();
      final matchesQuery = q.isEmpty ||
          r.title.toLowerCase().contains(q) ||
          r.category.toLowerCase().contains(q);
      return matchesCategory && matchesQuery;
    }).toList();

    return Scaffold(
      body: ZemyoraLoadingOverlay(
        isLoading: _isLoading,
        child: ZemyoraBackground(
          child: SafeArea(
            child: Column(
              children: [
                const ZemyoraPageHeader(title: 'Recorded meditation'),
                Expanded(
                  child: RefreshIndicator(
                    color: ZemyoraColors.forestGreen,
                    onRefresh: _loadRecordings,
                    child: ListView(
                      padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 24.h),
                      children: [
                        Text(
                          'Take a mindful pause',
                          style: TextStyle(
                            fontSize: 22.sp,
                            fontWeight: FontWeight.w800,
                            color: ZemyoraColors.headingDark,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          'Choose a guided recording to practice anytime.',
                          style: TextStyle(
                            fontSize: 13.sp,
                            color: ZemyoraColors.mutedText,
                          ),
                        ),
                        SizedBox(height: 14.h),
                        TextField(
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
                            children: _categories.map((cat) {
                              final selected = _selectedCategory == cat;
                              return Padding(
                                padding: EdgeInsets.only(right: 8.w),
                                child: ChoiceChip(
                                  label: Text(cat),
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
                                  onSelected: (_) =>
                                      setState(() => _selectedCategory = cat),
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
                            padding: EdgeInsets.symmetric(vertical: 32.h),
                            child: Center(
                              child: Text(
                                'No meditation recordings found.',
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  color: ZemyoraColors.mutedText,
                                ),
                              ),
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
                                fontWeight: FontWeight.w600,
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
                              childAspectRatio: 0.82,
                            ),
                            itemBuilder: (context, index) {
                              final r = recordings[index];
                              return ZemyoraCard(
                                padding: EdgeInsets.all(12.w),
                                onTap: () {
                                  Navigator.of(context).pushNamed(
                                    MeditationRecordingDetailsScreen.routeName,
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
                                      '${r.durationLabel} • ${r.category}',
                                      style: TextStyle(
                                        fontSize: 11.5.sp,
                                        color: ZemyoraColors.mutedText,
                                      ),
                                    ),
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
