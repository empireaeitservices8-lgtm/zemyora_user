import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:zemyora/features/login/view/login_screen.dart';
import 'package:zemyora/features/main_page/view/main_page_screen.dart';
import 'package:zemyora/features/splashscreen/view_model/splash_view_model.dart';
import 'package:zemyora/providers/theme_provider.dart';
import 'package:zemyora/widgets/zemyora_background.dart';
import 'package:zemyora/widgets/zemyora_logo.dart';

/// UI screen for Splash Screen in the Splash & Session Bootstrap feature.
class SplashScreen extends StatefulWidget {
  static const routeName = '/SplashScreen';

  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final SplashViewModel _splashViewModel;
  late final AnimationController _animationController;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _splashViewModel = SplashViewModel();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    );
    _scaleAnimation = Tween<double>(begin: 0.92, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic),
    );

    _animationController.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ThemeProvider>().applySavedTheme(context);
      _splashViewModel.init(
        onReady: (isLoggedIn) {
          if (!mounted) return;
          Navigator.pushReplacementNamed(
            context,
            isLoggedIn ? MainPageScreen.routeName : LoginScreen.routeName,
          );
        },
      );
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    _splashViewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: ChangeNotifierProvider.value(
        value: _splashViewModel,
        child: Scaffold(
          body: ZemyoraBackground(
            child: SafeArea(
              top: false,
              child: Center(
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: ScaleTransition(
                    scale: _scaleAnimation,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ZemyoraLogoBadge(size: 168.w),
                        SizedBox(height: 20.h),
                        Text(
                          'Zemyora',
                          style: TextStyle(
                            fontSize: 40.sp,
                            fontWeight: FontWeight.w700,
                            color: ZemyoraColors.forestGreen,
                            letterSpacing: -0.5,
                            height: 1.1,
                          ),
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          'AYURVEDA WELLNESS RETREAT',
                          style: TextStyle(
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w500,
                            color: ZemyoraColors.bodyDark,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
