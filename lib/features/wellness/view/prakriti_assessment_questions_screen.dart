import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/wellness/model/prakriti_model.dart';
import 'package:zemyora/features/wellness/repo/wellness_repo.dart';
import 'package:zemyora/features/wellness/view/prakriti_assessment_result_screen.dart';
import 'package:zemyora/utils/api_helper.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_loader.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';

/// UI screen for Prakriti Assessment Questions Screen in the Wellness & Prakriti feature.
/// Uses APIs: GET /api/v1/health-records/prakriti/questionnaire/, POST /api/v1/health-records/prakriti/assessments/.
class PrakritiAssessmentQuestionsScreen extends StatefulWidget {
  static const String routeName = '/prakriti-assessment-questions';

  const PrakritiAssessmentQuestionsScreen({super.key});

  @override
  State<PrakritiAssessmentQuestionsScreen> createState() =>
      _PrakritiAssessmentQuestionsScreenState();
}

class _PrakritiAssessmentQuestionsScreenState
    extends State<PrakritiAssessmentQuestionsScreen> {
  final WellnessRepo _repo = WellnessRepo();
  PrakritiQuestionnaireModel? _questionnaire;
  final Map<int, int> _selectedOptions = {};
  bool _isLoading = true;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadQuestionnaire();
  }

  /// Loads the Prakriti questionnaire from GET /api/v1/health-records/prakriti/questionnaire/.
  Future<void> _loadQuestionnaire() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final fetched = await _repo.getPrakritiQuestionnaire();
      if (!mounted) return;
      setState(() {
        _questionnaire = fetched;
        _selectedOptions.clear();
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = ApiHelper.extractError(
          e,
          fallback: 'Unable to load questionnaire.',
        );
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  /// Submits the selected answers to POST /api/v1/health-records/prakriti/assessments/.
  Future<void> _submitAssessment() async {
    if (_isSubmitting) return;
    final questions = _questionnaire?.questions ?? const [];
    if (questions.isEmpty) return;

    if (_selectedOptions.length < questions.length) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(duration: const Duration(seconds: 1), 
            backgroundColor: Color(0xFF9E2A2B),
            content: Text(
              'Please answer all questions before continuing.',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final answers = questions
          .map(
            (q) => <String, int>{
              'question_id': q.id,
              'option_id': _selectedOptions[q.id]!,
            },
          )
          .toList();

      final result = await _repo.submitPrakritiAssessment(answers);
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed(
        PrakritiAssessmentResultScreen.routeName,
        arguments: result,
      );
    } catch (e) {
      if (!mounted) return;
      final msg = ApiHelper.extractError(
        e,
        fallback: 'Unable to submit Prakriti assessment.',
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
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    final questions = _questionnaire?.questions ?? const [];

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: ZemyoraLoadingOverlay(
          isLoading: _isLoading || _isSubmitting,
          child: ZemyoraBackground(
            child: SafeArea(
              top: false,
              child: Column(
                children: [
                  Expanded(
                    child: RefreshIndicator(
                      color: ZemyoraColors.forestGreen,
                      onRefresh: _loadQuestionnaire,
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
                                      color:
                                          Colors.white.withValues(alpha: 0.94),
                                      shape: const CircleBorder(),
                                      child: InkWell(
                                        onTap: () =>
                                            Navigator.maybePop(context),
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
                                    'Prakriti assessment',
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
                              _questionnaire?.title.isNotEmpty == true
                                  ? _questionnaire!.title
                                  : 'Tell us about yourself',
                              style: TextStyle(
                                fontSize: 22.sp,
                                fontWeight: FontWeight.w800,
                                color: ZemyoraColors.headingDark,
                                letterSpacing: -0.3,
                              ),
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              _questionnaire?.description.isNotEmpty == true
                                  ? _questionnaire!.description
                                  : 'Choose one answer for each question.',
                              style: TextStyle(
                                fontSize: 11.5.sp,
                                color: ZemyoraColors.mutedText,
                              ),
                            ),
                            SizedBox(height: 18.h),

                            if (_errorMessage != null && questions.isEmpty)
                              Container(
                                width: double.infinity,
                                padding: EdgeInsets.all(18.w),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFAF9F4)
                                      .withValues(alpha: 0.90),
                                  borderRadius: BorderRadius.circular(22.r),
                                  border: Border.all(
                                    color:
                                        Colors.white.withValues(alpha: 0.92),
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
                                      onPressed: _loadQuestionnaire,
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
                              ...List.generate(questions.length, (idx) {
                                final q = questions[idx];
                                final selectedOptId = _selectedOptions[q.id];
                                return Padding(
                                  padding: EdgeInsets.only(bottom: 14.h),
                                  child: _QuestionCard(
                                    question: '${idx + 1}. ${q.text}',
                                    options: q.options,
                                    selectedOptionId: selectedOptId,
                                    onSelect: (optId) => setState(
                                      () => _selectedOptions[q.id] = optId,
                                    ),
                                  ),
                                );
                              }),
                            SizedBox(height: 4.h),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // View assessment result CTA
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
                          onTap: (_isLoading || _isSubmitting || questions.isEmpty)
                              ? null
                              : _submitAssessment,
                          borderRadius: BorderRadius.circular(28.r),
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 24.w),
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                Text(
                                  _isSubmitting
                                      ? 'Submitting...'
                                      : 'View assessment result',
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

class _QuestionCard extends StatelessWidget {
  final String question;
  final List<PrakritiOptionModel> options;
  final int? selectedOptionId;
  final ValueChanged<int> onSelect;

  const _QuestionCard({
    required this.question,
    required this.options,
    required this.selectedOptionId,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: const Color(0xFFFAF9F4).withValues(alpha: 0.90),
        borderRadius: BorderRadius.circular(22.r),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.92),
          width: 1.1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            question,
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w700,
              color: ZemyoraColors.headingDark,
            ),
          ),
          SizedBox(height: 12.h),
          ...List.generate(options.length, (i) {
            final opt = options[i];
            final isSelected = opt.id == selectedOptionId;
            return Padding(
              padding:
                  EdgeInsets.only(bottom: i == options.length - 1 ? 0 : 8.h),
              child: GestureDetector(
                onTap: () => onSelect(opt.id),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(
                    horizontal: 14.w,
                    vertical: 11.h,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFFD9E7D0)
                        : Colors.white.withValues(alpha: 0.92),
                    borderRadius: BorderRadius.circular(24.r),
                    border: Border.all(
                      color: isSelected
                          ? ZemyoraColors.forestGreen
                          : const Color(0xFFE5E8DF),
                      width: isSelected ? 1.1 : 1.0,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 18.w,
                        height: 18.w,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected
                                ? ZemyoraColors.forestGreen
                                : ZemyoraColors.inactiveDot,
                            width: 1.5,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: isSelected
                            ? Container(
                                width: 8.w,
                                height: 8.w,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: ZemyoraColors.forestGreen,
                                ),
                              )
                            : null,
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Text(
                          opt.text,
                          style: TextStyle(
                            fontSize: 12.5.sp,
                            fontWeight:
                                isSelected ? FontWeight.w700 : FontWeight.w400,
                            color: ZemyoraColors.headingDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
