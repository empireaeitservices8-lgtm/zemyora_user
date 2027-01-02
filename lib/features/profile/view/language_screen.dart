import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zemyora/features/profile/model/language_config_model.dart';
import 'package:zemyora/features/profile/repo/profile_repo.dart';
import 'package:zemyora/utils/api_helper.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_loader.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';
import 'package:zemyora/widgets/zemyora_ui_components.dart';

/// UI screen for Language Screen in the Profile & Account Settings feature.
/// Uses APIs: PATCH /api/v1/accounts/me/, GET /api/v1/config/languages/.
class LanguageScreen extends StatefulWidget {
  static const String routeName = '/language';

  const LanguageScreen({super.key});

  @override
  State<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends State<LanguageScreen> {
  final ProfileRepo _repo = ProfileRepo();
  List<LanguageOptionModel> _languages = const [
    LanguageOptionModel(code: 'en', name: 'English', nativeName: 'English'),
    LanguageOptionModel(code: 'hi', name: 'Hindi', nativeName: 'हिन्दी'),
    LanguageOptionModel(code: 'ml', name: 'Malayalam', nativeName: 'മലയാളം'),
    LanguageOptionModel(code: 'ta', name: 'Tamil', nativeName: 'தமிழ்'),
  ];
  String _selectedCode = 'en';
  bool _isLoading = true;
  bool _isSaving = false;
  bool _didInitArgs = false;

  @override
  void initState() {
    super.initState();
    _loadLanguages();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_didInitArgs) {
      _didInitArgs = true;
      final arg = ModalRoute.of(context)?.settings.arguments;
      if (arg is String && arg.trim().isNotEmpty) {
        _selectedCode = arg.trim().toLowerCase();
      }
    }
  }

  /// Handles loadLanguages by calling PATCH /api/v1/accounts/me/, GET /api/v1/config/languages/.
  Future<void> _loadLanguages() async {
    setState(() => _isLoading = true);
    try {
      final fetched = await _repo.getLanguages();
      if (!mounted) return;
      if (fetched.isNotEmpty) {
        setState(() {
          _languages = fetched;
          if (!_languages.any((l) => l.code == _selectedCode)) {
            _selectedCode = _languages.first.code;
          }
        });
      }
    } catch (_) {
      // Keep default options if config fetch fails.
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String get _selectedName {
    for (final l in _languages) {
      if (l.code == _selectedCode) return l.name;
    }
    return _selectedCode.toUpperCase();
  }

  /// Handles saveLanguage by calling PATCH /api/v1/accounts/me/.
  Future<void> _saveLanguage() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    try {
      await _repo.updateProfile({'language': _selectedCode});
      if (!mounted) return;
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
                    'Language set to $_selectedName',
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
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      final msg = ApiHelper.extractError(
        e,
        fallback: 'Unable to update language.',
      );
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFF9E2A2B),
            duration: const Duration(seconds: 1),
            content: Row(
              children: [
                Icon(
                  Icons.error_outline_rounded,
                  color: Colors.white,
                  size: 20.sp,
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: Text(
                    msg,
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
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ZemyoraLoadingOverlay(
        isLoading: _isLoading || _isSaving,
        child: ZemyoraBackground(
          child: SafeArea(
            child: Column(
              children: [
                const ZemyoraPageHeader(title: 'Language'),
                Expanded(
                  child: RefreshIndicator(
                    color: ZemyoraColors.forestGreen,
                    onRefresh: _loadLanguages,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 24.h),
                      children: [
                        Text(
                          'Choose your language',
                          style: TextStyle(
                            fontSize: 22.sp,
                            fontWeight: FontWeight.w800,
                            color: ZemyoraColors.headingDark,
                          ),
                        ),
                        SizedBox(height: 14.h),
                        ..._languages.map(
                          (lang) => Padding(
                            padding: EdgeInsets.only(bottom: 10.h),
                            child: ZemyoraCard(
                              onTap: () =>
                                  setState(() => _selectedCode = lang.code),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          lang.name,
                                          style: TextStyle(
                                            fontSize: 15.sp,
                                            fontWeight: FontWeight.w700,
                                            color: ZemyoraColors.headingDark,
                                          ),
                                        ),
                                        if (lang.nativeName.isNotEmpty &&
                                            lang.nativeName != lang.name) ...[
                                          SizedBox(height: 2.h),
                                          Text(
                                            lang.nativeName,
                                            style: TextStyle(
                                              fontSize: 12.sp,
                                              color: ZemyoraColors.mutedText,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  Radio<String>(
                                    value: lang.code,
                                    groupValue: _selectedCode,
                                    activeColor: ZemyoraColors.forestGreen,
                                    onChanged: (v) {
                                      if (v != null) {
                                        setState(() => _selectedCode = v);
                                      }
                                    },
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
                Padding(
                  padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 20.h),
                  child: ZemyoraPrimaryButton(
                    label: _isSaving ? 'Saving...' : 'Save language',
                    onPressed: _isSaving ? () {} : _saveLanguage,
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
