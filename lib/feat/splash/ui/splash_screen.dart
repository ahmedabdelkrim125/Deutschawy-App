import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/storage/app_prefs.dart';
import '../../../core/supabase/supabase_service.dart';
import '../../../core/utils/responsive_extension.dart';
import 'widgets/splash_background.dart';
import 'widgets/splash_flag_bar.dart';
import 'widgets/splash_logo.dart';
import 'widgets/splash_title.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2800),
  );
  late final AnimationController _exit = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 550),
  );

  @override
  void initState() {
    super.initState();
    _run();
  }

  Future<void> _run() async {
    final sessionCheck = SupabaseService.instance.hasActiveSession();
    await _intro.forward();
    await Future<void>.delayed(const Duration(milliseconds: 450));
    if (!mounted) return;
    await _exit.forward();
    if (!mounted) return;
    final done = context.read<AppPrefs>().onboardingDone;
    if (!done) {
      Navigator.of(context).pushReplacementNamed(AppRoutes.onboarding);
      return;
    }
    final hasSession = await sessionCheck;
    if (!mounted) return;
    Navigator.of(
      context,
    ).pushReplacementNamed(hasSession ? AppRoutes.home : AppRoutes.auth);
  }

  @override
  void dispose() {
    _intro.dispose();
    _exit.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBuilder(
        animation: _exit,
        builder: (context, child) {
          final t = Curves.easeInCubic.transform(_exit.value);
          return Opacity(
            opacity: 1 - t,
            child: Transform.scale(scale: 1 + 0.06 * t, child: child),
          );
        },
        child: Stack(
          fit: StackFit.expand,
          children: [
            SplashBackground(animation: _intro),
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SplashLogo(animation: _intro),
                  SizedBox(height: 8.h),
                  SplashTitle(animation: _intro),
                  SizedBox(height: 20.h),
                  SplashFlagBar(animation: _intro),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
