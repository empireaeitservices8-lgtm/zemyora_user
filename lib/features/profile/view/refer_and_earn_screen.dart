import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:zemyora/features/profile/model/referral_model.dart';
import 'package:zemyora/features/profile/repo/profile_repo.dart';
import 'package:zemyora/utils/api_helper.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_loader.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';

/// UI screen for Refer And Earn Screen in the Profile & Account Settings feature.
/// Uses APIs: GET /api/v1/referrals/me/, GET /api/v1/referrals/tracking/.
class ReferAndEarnScreen extends StatefulWidget {
  static const String routeName = '/refer-and-earn';

  const ReferAndEarnScreen({super.key});

  @override
  State<ReferAndEarnScreen> createState() => _ReferAndEarnScreenState();
}

class _ReferAndEarnScreenState extends State<ReferAndEarnScreen> {
  final ProfileRepo _repo = ProfileRepo();
  ReferralMeModel _me = const ReferralMeModel();
  ReferralTrackingModel _tracking = const ReferralTrackingModel();
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  /// Handles loadData by calling GET /api/v1/referrals/me/, GET /api/v1/referrals/tracking/.
  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      ReferralMeModel? fetchedMe;
      ReferralTrackingModel? fetchedTracking;

      await Future.wait([
        _repo.getReferralMe().then((v) => fetchedMe = v),
        _repo
            .getReferralTracking()
            .then((v) => fetchedTracking = v)
            .catchError((_) {}),
      ]);

      if (!mounted) return;
      setState(() {
        if (fetchedMe != null) _me = fetchedMe!;
        if (fetchedTracking != null) _tracking = fetchedTracking!;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = ApiHelper.extractError(
          e,
          fallback: 'Unable to load referral details.',
        );
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String get _referralShareLink => _me.shareLink.isNotEmpty
      ? _me.shareLink
      : (_me.referralCode.isNotEmpty
          ? 'https://zemyora.app/invite/${_me.referralCode}'
          : '');

  void _copyLink(BuildContext context, String message) {
    final link = _referralShareLink;
    if (link.isEmpty) return;
    Clipboard.setData(ClipboardData(text: link));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFF233B2C),
          duration: const Duration(seconds: 1),
          content: Row(
            children: [
              Icon(
                Icons.check_circle_rounded,
                color: const Color(0xFFB7E4C7),
                size: 20.sp,
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
  }

  /// Performs share via whats app action.
  Future<void> _shareViaWhatsApp(BuildContext context) async {
    final link = _referralShareLink;
    if (link.isEmpty) return;

    final codePart =
        _me.referralCode.isNotEmpty ? ' Use my code ${_me.referralCode}.' : '';
    final text = 'Join me on Zemyora for Ayurveda & holistic wellness!$codePart $link';
    final encoded = Uri.encodeComponent(text);

    try {
      final appUri = Uri.parse('whatsapp://send?text=$encoded');
      bool launched = await launchUrl(
        appUri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched) {
        final webUri = Uri.parse('https://wa.me/?text=$encoded');
        launched = await launchUrl(
          webUri,
          mode: LaunchMode.externalApplication,
        );
      }
      if (!launched && context.mounted) {
        _copyLink(context, 'WhatsApp not found. Referral link copied!');
      }
    } catch (_) {
      if (context.mounted) {
        _copyLink(context, 'Unable to open WhatsApp. Referral link copied!');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;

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
                      onRefresh: _loadData,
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
                                'Refer and earn',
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

                        // Dark forest-green referral hero card
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(20.w),
                          decoration: BoxDecoration(
                            color: ZemyoraColors.forestGreen,
                            borderRadius: BorderRadius.circular(24.r),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Share wellness',
                                      style: TextStyle(
                                        fontSize: 19.sp,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.white,
                                        letterSpacing: -0.3,
                                      ),
                                    ),
                                    SizedBox(height: 6.h),
                                    Text(
                                      'Invite friends to Zemyora.',
                                      style: TextStyle(
                                        fontSize: 11.5.sp,
                                        color: Colors.white
                                            .withValues(alpha: 0.80),
                                      ),
                                    ),
                                    SizedBox(height: 24.h),
                                    Text(
                                      'Your referral code',
                                      style: TextStyle(
                                        fontSize: 11.sp,
                                        color: Colors.white
                                            .withValues(alpha: 0.72),
                                      ),
                                    ),
                                    SizedBox(height: 6.h),
                                    Text(
                                      _me.referralCode.isNotEmpty
                                          ? _me.referralCode
                                          : '—',
                                      style: TextStyle(
                                        fontSize: 17.5.sp,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 1.0,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(width: 12.w),
                              Container(
                                width: 74.w,
                                height: 74.w,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white.withValues(alpha: 0.16),
                                ),
                                alignment: Alignment.center,
                                child: Icon(
                                  Icons.card_giftcard_outlined,
                                  size: 30.sp,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 14.h),

                        // Referral link card
                        Material(
                          color: const Color(0xFFFAF9F4).withValues(alpha: 0.90),
                          borderRadius: BorderRadius.circular(20.r),
                          child: InkWell(
                            onTap: () =>
                                _copyLink(context, 'Referral link copied'),
                            borderRadius: BorderRadius.circular(20.r),
                            child: Container(
                              width: double.infinity,
                              padding: EdgeInsets.symmetric(
                                horizontal: 18.w,
                                vertical: 16.h,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20.r),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.92),
                                  width: 1.1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Your referral link',
                                          style: TextStyle(
                                            fontSize: 10.5.sp,
                                            color: ZemyoraColors.mutedText,
                                          ),
                                        ),
                                        SizedBox(height: 4.h),
                                        Text(
                                          _me.displayLink,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 13.sp,
                                            fontWeight: FontWeight.w700,
                                            color: ZemyoraColors.headingDark,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Icon(
                                    Icons.copy_outlined,
                                    size: 20.sp,
                                    color: ZemyoraColors.forestGreen,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: 14.h),

                        // Two metric cards
                        Row(
                          children: [
                            Expanded(
                              child: _ReferralMetricCard(
                                label: 'Friends joined',
                                value: '${_me.totalReferrals}',
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: _ReferralMetricCard(
                                label: 'Rewards earned',
                                value: _me.formattedTotalEarned,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 22.h),

                        // Referral activity
                        Text(
                          'Referral activity',
                          style: TextStyle(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w800,
                            color: ZemyoraColors.headingDark,
                          ),
                        ),
                        SizedBox(height: 12.h),
                        if (_errorMessage != null &&
                            _tracking.referrals.isEmpty)
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.all(16.w),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFAF9F4)
                                  .withValues(alpha: 0.90),
                              borderRadius: BorderRadius.circular(20.r),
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
                                    fontSize: 12.5.sp,
                                    color: ZemyoraColors.headingDark,
                                  ),
                                ),
                                SizedBox(height: 8.h),
                                TextButton(
                                  onPressed: _loadData,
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
                        else if (!_isLoading && _tracking.referrals.isEmpty)
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.all(18.w),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFAF9F4)
                                  .withValues(alpha: 0.90),
                              borderRadius: BorderRadius.circular(20.r),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.92),
                                width: 1.1,
                              ),
                            ),
                            child: Text(
                              'No referrals yet. Share your link to earn rewards!',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12.5.sp,
                                color: ZemyoraColors.mutedText,
                              ),
                            ),
                          )
                        else
                          ..._tracking.referrals.map(
                            (ref) => Padding(
                              padding: EdgeInsets.only(bottom: 10.h),
                              child: _ReferralActivityCard(
                                title: ref.referredUserName,
                                subtitle: ref.statusSubtitle,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                ),

                // Share referral link CTA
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
                        onTap: () => _shareViaWhatsApp(context),
                        borderRadius: BorderRadius.circular(28.r),
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 24.w),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Text(
                                'Share referral link',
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

class _ReferralMetricCard extends StatelessWidget {
  final String label;
  final String value;

  const _ReferralMetricCard({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: const Color(0xFFFAF9F4).withValues(alpha: 0.90),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.92),
          width: 1.1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11.sp,
              color: ZemyoraColors.mutedText,
            ),
          ),
          SizedBox(height: 12.h),
          Text(
            value,
            style: TextStyle(
              fontSize: 20.sp,
              fontWeight: FontWeight.w800,
              color: ZemyoraColors.forestGreen,
            ),
          ),
        ],
      ),
    );
  }
}

class _ReferralActivityCard extends StatelessWidget {
  final String title;
  final String subtitle;

  const _ReferralActivityCard({
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: const Color(0xFFFAF9F4).withValues(alpha: 0.90),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.92),
          width: 1.1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40.w,
            height: 40.w,
            decoration: BoxDecoration(
              color: const Color(0xFFE2ECD6),
              borderRadius: BorderRadius.circular(12.r),
            ),
            alignment: Alignment.center,
            child: Icon(
              Icons.card_giftcard_outlined,
              size: 19.sp,
              color: ZemyoraColors.forestGreen,
            ),
          ),
          SizedBox(width: 12.w),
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
                SizedBox(height: 2.h),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 11.sp,
                    color: ZemyoraColors.mutedText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
