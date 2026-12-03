import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/const/app_text_styles.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/responsive_extension.dart';
import '../../../../core/widgets/app_circle_button.dart';
import '../../../../core/widgets/fade_slide_in.dart';
import '../../../../core/widgets/language_button.dart';
import '../../../../core/widgets/theme_toggle_button.dart';

class AuthScaffold extends StatefulWidget {
  const AuthScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.children,
    this.image,
    this.imageHeight = 190,
  });

  final String title;
  final String subtitle;
  final String? image;
  final double imageHeight;
  final List<Widget> children;

  @override
  State<AuthScaffold> createState() => _AuthScaffoldState();
}

class _AuthScaffoldState extends State<AuthScaffold>
    with SingleTickerProviderStateMixin {
  late final AnimationController _float;

  @override
  void initState() {
    super.initState();
    _float = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();
  }

  @override
  void dispose() {
    _float.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final showImage = widget.image != null && !context.isKeyboardVisible;
    final canPop = Navigator.of(context).canPop();

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
        body: SafeArea(
          child: AdaptiveContentWrapper(
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 24.w,
                    vertical: 12.h,
                  ),
                  child: Row(
                    children: [
                      if (canPop)
                        AppCircleButton(
                          onTap: () => Navigator.of(context).maybePop(),
                          child: Icon(
                            Icons.arrow_back_rounded,
                            size: 22.r,
                            color: palette.text,
                          ),
                        ),
                      const Spacer(),
                      const LanguageButton(),
                      SizedBox(width: 10.w),
                      const ThemeToggleButton(),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    physics: const BouncingScrollPhysics(),
                    padding: EdgeInsets.symmetric(horizontal: 24.w),
                    child: Column(
                      children: [
                        if (widget.image != null)
                          AnimatedCrossFade(
                            duration: const Duration(milliseconds: 220),
                            sizeCurve: Curves.easeOutCubic,
                            crossFadeState: showImage
                                ? CrossFadeState.showFirst
                                : CrossFadeState.showSecond,
                            firstChild: _FloatingImage(
                              image: widget.image!,
                              height: widget.imageHeight.h,
                              float: _float,
                            ),
                            secondChild: const SizedBox(
                              width: double.infinity,
                            ),
                          ),
                        FadeSlideIn(
                          index: 1,
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 250),
                            child: Column(
                              key: ValueKey<String>(widget.title),
                              children: [
                                Text(
                                  widget.title,
                                  textAlign: TextAlign.center,
                                  style: AppTextStyles.onboardingTitle(context),
                                ),
                                SizedBox(height: 10.h),
                                Text(
                                  widget.subtitle,
                                  textAlign: TextAlign.center,
                                  style: AppTextStyles.onboardingSubtitle(
                                    context,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(height: 28.h),
                        ...widget.children,
                        SizedBox(height: 24.h),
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

class _FloatingImage extends StatelessWidget {
  const _FloatingImage({
    required this.image,
    required this.height,
    required this.float,
  });

  final String image;
  final double height;
  final Animation<double> float;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;

    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: float,
        child: Image.asset(
          image,
          height: height,
          fit: BoxFit.contain,
          gaplessPlayback: true,
        ),
        builder: (context, cachedImage) {
          final bob = math.sin(float.value * 2 * math.pi);

          return Column(
            children: [
              Transform.translate(
                offset: Offset(0, bob * 7.h),
                child: cachedImage,
              ),
              SizedBox(height: 8.h),
              Container(
                width: 120.w * (1 - 0.1 * bob),
                height: 10.h,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(40.r),
                  color: palette.text.withValues(alpha: 0.08),
                ),
              ),
              SizedBox(height: 22.h),
            ],
          );
        },
      ),
    );
  }
}
