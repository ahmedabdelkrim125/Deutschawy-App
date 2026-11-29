import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/storage/app_prefs.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/utils/responsive_extension.dart';
import '../data/repo/onboarding_repo.dart';
import '../logic/onboarding_cubit.dart';
import 'widgets/onboarding_bottom.dart';
import 'widgets/onboarding_page_content.dart';
import 'widgets/onboarding_top_bar.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<OnboardingCubit>(
      create: (context) =>
          OnboardingCubit(const OnboardingRepo(), context.read<AppPrefs>()),
      child: const _OnboardingView(),
    );
  }
}

class _OnboardingView extends StatefulWidget {
  const _OnboardingView();

  @override
  State<_OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<_OnboardingView>
    with TickerProviderStateMixin {
  final PageController _pageController = PageController();

  late final AnimationController _float = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  )..repeat();

  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..forward();

  late final Animation<double> _topAnimation = CurvedAnimation(
    parent: _intro,
    curve: const Interval(0.0, 0.55, curve: Curves.easeOutCubic),
  );

  late final Animation<double> _pagesAnimation = CurvedAnimation(
    parent: _intro,
    curve: const Interval(0.1, 0.8, curve: Curves.easeOutCubic),
  );

  late final Animation<double> _bottomAnimation = CurvedAnimation(
    parent: _intro,
    curve: const Interval(0.4, 1.0, curve: Curves.easeOutCubic),
  );

  @override
  void dispose() {
    _pageController.dispose();
    _float.dispose();
    _intro.dispose();
    super.dispose();
  }

  Future<void> _onNext() async {
    final cubit = context.read<OnboardingCubit>();
    if (cubit.isLast) {
      await _finish();
      return;
    }
    await _pageController.nextPage(
      duration: const Duration(milliseconds: 650),
      curve: Curves.easeOutQuart,
    );
  }

  Future<void> _finish() async {
    final navigator = Navigator.of(context);
    await context.read<OnboardingCubit>().complete();
    if (!mounted) return;
    navigator.pushReplacementNamed(AppRoutes.auth);
  }

  Widget _enter(
    Animation<double> animation,
    Offset from,
    Widget child, {
    double scale = 1,
  }) {
    final scaleAnimation = animation.drive(
      Tween<double>(
        begin: scale,
        end: 1,
      ).chain(CurveTween(curve: Curves.easeOutBack)),
    );

    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: from,
          end: Offset.zero,
        ).animate(animation),
        child: ScaleTransition(scale: scaleAnimation, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<OnboardingCubit>();
    final items = cubit.items;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final rtl = Directionality.of(context) == TextDirection.rtl;

    return Scaffold(
      backgroundColor: dark ? context.colors.background : Colors.white,
      body: SafeArea(
        child: AdaptiveContentWrapper(
          child: Column(
            children: [
              _enter(
                _topAnimation,
                const Offset(0, -0.4),
                OnboardingTopBar(onSkip: _finish),
              ),
              Expanded(
                child: _enter(
                  _pagesAnimation,
                  const Offset(0, 0.04),
                  PageView.builder(
                    controller: _pageController,
                    reverse: rtl,
                    itemCount: items.length,
                    physics: const BouncingScrollPhysics(),
                    onPageChanged: cubit.onPageChanged,
                    itemBuilder: (context, index) {
                      return OnboardingPageContent(
                        item: items[index],
                        index: index,
                        controller: _pageController,
                        float: _float,
                      );
                    },
                  ),
                  scale: 0.88,
                ),
              ),
              _enter(
                _bottomAnimation,
                const Offset(0, 0.6),
                OnboardingBottom(controller: _pageController, onNext: _onNext),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
