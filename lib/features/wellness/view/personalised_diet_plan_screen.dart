import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/my_appointments/view/treatment_plan_screen.dart';
import 'package:zemyora/features/wellness/model/wellness_enrollment_model.dart';
import 'package:zemyora/features/wellness/repo/wellness_repo.dart';
import 'package:zemyora/utils/api_helper.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_loader.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

/// UI screen for Personalised Diet Plan Screen in the Wellness & Prakriti feature.
/// Uses APIs: GET /api/v1/wellness/enrollments/.
class PersonalisedDietPlanScreen extends StatefulWidget {
  static const String routeName = '/personalised-diet-plan';

  const PersonalisedDietPlanScreen({super.key});

  @override
  State<PersonalisedDietPlanScreen> createState() =>
      _PersonalisedDietPlanScreenState();
}

class _PersonalisedDietPlanScreenState
    extends State<PersonalisedDietPlanScreen> {
  final WellnessRepo _repo = WellnessRepo();
  WellnessEnrollmentModel? _enrollment;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadDietPlan();
  }

  /// Loads enrolled wellness programme and diet plan from GET /api/v1/wellness/enrollments/.
  Future<void> _loadDietPlan() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final list = await _repo.getWellnessEnrollments();
      if (!mounted) return;
      WellnessEnrollmentModel? active;
      for (final item in list) {
        if (item.status.toUpperCase() == 'ACTIVE') {
          active = item;
          break;
        }
      }
      active ??= list.isNotEmpty ? list.first : null;
      setState(() => _enrollment = active);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = ApiHelper.extractError(
          e,
          fallback: 'Unable to load personalised diet plan.',
        );
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final programme = _enrollment?.programme;
    final meals = programme?.parsedMeals ?? const <DietPlanMealEntry>[];

    return Scaffold(
      body: ZemyoraLoadingOverlay(
        isLoading: _isLoading,
        child: ZemyoraBackground(
          child: SafeArea(
            child: Column(
              children: [
                const ZemyoraPageHeader(title: 'Personalised diet plan'),
                Expanded(
                  child: RefreshIndicator(
                    color: ZemyoraColors.forestGreen,
                    onRefresh: _loadDietPlan,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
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
                        ZemyoraCard(
                          child: Row(
                            children: [
                              const Icon(
                                Icons.restaurant_menu_rounded,
                                color: ZemyoraColors.forestGreen,
                              ),
                              SizedBox(width: 12.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      programme?.title.isNotEmpty == true
                                          ? programme!.title
                                          : 'Personalised daily menu',
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.w700,
                                        color: ZemyoraColors.headingDark,
                                      ),
                                    ),
                                    SizedBox(height: 2.h),
                                    Text(
                                      programme?.description.isNotEmpty == true
                                          ? programme!.description
                                          : 'Tailored to your Ayurvedic balance',
                                      style: TextStyle(
                                        fontSize: 12.sp,
                                        color: ZemyoraColors.mutedText,
                                      ),
                                    ),
                                    if (programme?.supervisingDoctorName
                                            .isNotEmpty ==
                                        true) ...[
                                      SizedBox(height: 3.h),
                                      Text(
                                        'Guided by ${programme!.supervisingDoctorName}',
                                        style: TextStyle(
                                          fontSize: 11.5.sp,
                                          fontWeight: FontWeight.w600,
                                          color: ZemyoraColors.forestGreen,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 16.h),
                        const ZemyoraSectionTitle(title: "Today's meals"),
                        SizedBox(height: 8.h),
                        if (_errorMessage != null && meals.isEmpty)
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
                                  onPressed: _loadDietPlan,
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
                        else if (!_isLoading && meals.isEmpty)
                          ZemyoraCard(
                            padding: EdgeInsets.symmetric(
                              horizontal: 18.w,
                              vertical: 24.h,
                            ),
                            child: Text(
                              'No personalised diet plan assigned yet.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13.sp,
                                color: ZemyoraColors.mutedText,
                              ),
                            ),
                          )
                        else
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
                                        borderRadius:
                                            BorderRadius.circular(12.r),
                                      ),
                                      child: const Icon(
                                        Icons.eco_outlined,
                                        color: ZemyoraColors.forestGreen,
                                      ),
                                    ),
                                    SizedBox(width: 12.w),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            m.meal,
                                            style: TextStyle(
                                              fontSize: 14.5.sp,
                                              fontWeight: FontWeight.w700,
                                              color: ZemyoraColors.headingDark,
                                            ),
                                          ),
                                          SizedBox(height: 2.h),
                                          Text(
                                            m.items,
                                            style: TextStyle(
                                              fontSize: 12.sp,
                                              color: ZemyoraColors.mutedText,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (m.time.isNotEmpty) ...[
                                      SizedBox(width: 8.w),
                                      Text(
                                        m.time,
                                        style: TextStyle(
                                          fontSize: 12.sp,
                                          fontWeight: FontWeight.w700,
                                          color: ZemyoraColors.forestGreen,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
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
      ),
    );
  }
}
