import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/profile/model/membership_model.dart';
import 'package:zemyora/features/profile/repo/profile_repo.dart';
import 'package:zemyora/features/profile/view/review_membership_screen.dart';
import 'package:zemyora/utils/api_helper.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_loader.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';

/// UI screen for Membership Screen in the Profile & Account Settings feature.
/// Uses APIs: GET /api/v1/memberships/plans/.
class MembershipScreen extends StatefulWidget {
  static const String routeName = '/membership';

  const MembershipScreen({super.key});

  @override
  State<MembershipScreen> createState() => _MembershipScreenState();
}

class _MembershipScreenState extends State<MembershipScreen> {
  final ProfileRepo _repo = ProfileRepo();
  List<MembershipPlanModel> _plans = [];
  int? _selectedPlanId;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadPlans();
  }

  /// Loads available membership plans via GET /api/v1/memberships/plans/.
  Future<void> _loadPlans() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final fetched = await _repo.getMembershipPlans();
      if (!mounted) return;
      setState(() {
        _plans = fetched;
        if (_plans.isNotEmpty) {
          _selectedPlanId ??= _plans.first.id;
          if (!_plans.any((p) => p.id == _selectedPlanId)) {
            _selectedPlanId = _plans.first.id;
          }
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = ApiHelper.extractError(
          e,
          fallback: 'Unable to load membership plans.',
        );
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  MembershipPlanModel? get _selectedPlan {
    if (_plans.isEmpty) return null;
    for (final p in _plans) {
      if (p.id == _selectedPlanId) return p;
    }
    return _plans.first;
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    final activePlan = _selectedPlan;
    final benefits = (activePlan != null && activePlan.features.isNotEmpty)
        ? activePlan.features
        : const [
            'Eligible yoga and meditation content',
            'Plan-based library access',
          ];

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: ZemyoraLoadingOverlay(
          isLoading: _isLoading,
          child: ZemyoraBackground(
            child: SafeArea(
              top: false,
              child: Column(
                children: [
                  Expanded(
                    child: RefreshIndicator(
                      color: ZemyoraColors.forestGreen,
                      onRefresh: _loadPlans,
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(
                          parent: BouncingScrollPhysics(),
                        ),
                        padding:
                            EdgeInsets.fromLTRB(20.w, 30.spMin, 20.w, 20.h),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        // Top bar
                        SizedBox(
                          height: 42.h,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Material(
                                  color: Colors.white.withValues(alpha: 0.94),
                                  shape: const CircleBorder(),
                                  child: InkWell(
                                    onTap: () => Navigator.maybePop(context),
                                    customBorder: const CircleBorder(),
                                    child: SizedBox(
                                      width: 40.w,
                                      height: 40.w,
                                      child: Icon(
                                        Icons.arrow_back_rounded,
                                        size: 20.sp,
                                        color: ZemyoraColors.headingDark,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              Text(
                                'Membership',
                                style: TextStyle(
                                  fontSize: 17.sp,
                                  fontWeight: FontWeight.w700,
                                  color: ZemyoraColors.headingDark,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 18.h),

                        Text(
                          'Choose your membership',
                          style: TextStyle(
                            fontSize: 16.5.sp,
                            fontWeight: FontWeight.w800,
                            color: ZemyoraColors.headingDark,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          'Explore monthly and yearly access options.',
                          style: TextStyle(
                            fontSize: 11.5.sp,
                            color: ZemyoraColors.mutedText,
                          ),
                        ),
                        SizedBox(height: 18.h),

                        if (_errorMessage != null && _plans.isEmpty)
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.all(18.w),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFAF9F4)
                                  .withValues(alpha: 0.90),
                              borderRadius: BorderRadius.circular(22.r),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.92),
                                width: 1.1,
                              ),
                            ),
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
                                TextButton(
                                  onPressed: _loadPlans,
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
                        else
                          ..._plans.map(
                            (plan) => Padding(
                              padding: EdgeInsets.only(bottom: 14.h),
                              child: _PlanCard(
                                title: plan.name,
                                price: plan.priceWithInterval,
                                billingLabel: plan.description.isNotEmpty
                                    ? plan.description
                                    : (plan.isYearly
                                        ? 'Billed yearly'
                                        : 'Billed monthly'),
                                accessLabel: plan.accessLabel,
                                selected: _selectedPlanId == plan.id,
                                onTap: () =>
                                    setState(() => _selectedPlanId = plan.id),
                              ),
                            ),
                          ),
                        SizedBox(height: 2.h),

                        // Membership benefits card
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(18.w),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFAF9F4)
                                .withValues(alpha: 0.90),
                            borderRadius: BorderRadius.circular(22.r),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.92),
                              width: 1.1,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.auto_awesome_outlined,
                                    size: 20.sp,
                                    color: ZemyoraColors.forestGreen,
                                  ),
                                  SizedBox(width: 12.w),
                                  Text(
                                    'Membership benefits',
                                    style: TextStyle(
                                      fontSize: 13.5.sp,
                                      fontWeight: FontWeight.w700,
                                      color: ZemyoraColors.headingDark,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 10.h),
                              ...List.generate(benefits.length, (i) {
                                return Padding(
                                  padding: EdgeInsets.only(
                                    bottom: i == benefits.length - 1 ? 0 : 6.h,
                                  ),
                                  child: Text(
                                    benefits[i],
                                    style: TextStyle(
                                      fontSize: 11.5.sp,
                                      color: ZemyoraColors.mutedText,
                                    ),
                                  ),
                                );
                              }),
                            ],
                          ),
                        ),
                        SizedBox(height: 22.h),

                        Text(
                          'Live classes are paid per booked session.',
                          style: TextStyle(
                            fontSize: 11.5.sp,
                            fontWeight: FontWeight.w700,
                            color: ZemyoraColors.headingDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                ),

                // Continue to review CTA
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    20.w,
                    8.h,
                    20.w,
                    bottomInset > 0 ? 12.h : 20.h,
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    height: 54.h,
                    child: Material(
                      color: ZemyoraColors.forestGreen,
                      borderRadius: BorderRadius.circular(28.r),
                      child: InkWell(
                        onTap: activePlan == null
                            ? null
                            : () {
                                Navigator.of(context).pushNamed(
                                  ReviewMembershipScreen.routeName,
                                  arguments: activePlan,
                                );
                              },
                        borderRadius: BorderRadius.circular(28.r),
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 24.w),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Text(
                                'Continue to review',
                                style: TextStyle(
                                  fontSize: 14.5.sp,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                              Align(
                                alignment: Alignment.centerRight,
                                child: Icon(
                                  Icons.arrow_forward_rounded,
                                  color: Colors.white,
                                  size: 20.sp,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        ),
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  final String title;
  final String price;
  final String billingLabel;
  final String accessLabel;
  final bool selected;
  final VoidCallback onTap;

  const _PlanCard({
    required this.title,
    required this.price,
    required this.billingLabel,
    required this.accessLabel,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: double.infinity,
        padding: EdgeInsets.all(18.w),
        decoration: BoxDecoration(
          color: const Color(0xFFFAF9F4).withValues(alpha: 0.90),
          borderRadius: BorderRadius.circular(22.r),
          border: Border.all(
            color: selected
                ? ZemyoraColors.forestGreen.withValues(alpha: 0.55)
                : Colors.white.withValues(alpha: 0.92),
            width: selected ? 1.3 : 1.1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 13.5.sp,
                      fontWeight: FontWeight.w700,
                      color: ZemyoraColors.headingDark,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    price,
                    style: TextStyle(
                      fontSize: 21.sp,
                      fontWeight: FontWeight.w800,
                      color: ZemyoraColors.forestGreen,
                      letterSpacing: -0.3,
                    ),
                  ),
                  SizedBox(height: 6.h),
                  Text(
                    billingLabel,
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: ZemyoraColors.mutedText,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  Text(
                    accessLabel,
                    style: TextStyle(
                      fontSize: 11.5.sp,
                      color: ZemyoraColors.bodyDark,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 22.w,
              height: 22.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                border: Border.all(
                  color: selected
                      ? ZemyoraColors.forestGreen
                      : const Color(0xFFD5DCD0),
                  width: 1.5,
                ),
              ),
              alignment: Alignment.center,
              child: selected
                  ? Container(
                      width: 10.w,
                      height: 10.w,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: ZemyoraColors.forestGreen,
                      ),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
