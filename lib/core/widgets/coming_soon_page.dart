import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:solar_icons/solar_icons.dart';

import '../const/app_colors.dart';
import '../const/app_text_styles.dart';
import '../localization/app_strings.dart';
import '../localization/main_strings.dart';
import '../theme/app_palette.dart';
import '../utils/responsive_extension.dart';
import 'app_button.dart';

/// Reusable "Coming Soon" screen for features still under development.
class ComingSoonPage extends StatefulWidget {
  const ComingSoonPage({
    super.key,
    required this.featureTitle,
    required this.icon,
    this.description,
    this.highlights = const [],
    this.onAction,
    this.actionLabel,
  });

  final String featureTitle;
  final IconData icon;
  final String? description;
  final List<String> highlights;
  final VoidCallback? onAction;
  final String? actionLabel;

  @override
  State<ComingSoonPage> createState() => _ComingSoonPageState();
}

class _ComingSoonPageState extends State<ComingSoonPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _float = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  )..repeat();

  @override
  void dispose() {
    _float.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = context.strings;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        bottom: false,
        child: AdaptiveContentWrapper(
          child: Center(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.fromLTRB(24.w, 24.h, 24.w, 130.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 14.w,
                      vertical: 7.h,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.gold.withValues(alpha: isDark ? .18 : .25),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: AppColors.gold.withValues(alpha: .5),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          SolarIconsBold.stars,
                          size: 15.r,
                          color: isDark ? AppColors.gold : AppColors.ink,
                        ),
                        SizedBox(width: 6.w),
                        Text(
                          strings.comingSoon,
                          style: AppTextStyles.caption(context).copyWith(
                            color: isDark ? AppColors.gold : AppColors.ink,
                            fontWeight: FontWeight.w800,
                            fontSize: 12.sp,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 22.h),
                  AnimatedBuilder(
                    animation: _float,
                    builder: (context, child) {
                      final dy = math.sin(_float.value * 2 * math.pi) * 7.h;
                      return Transform.translate(
                        offset: Offset(0, dy),
                        child: child,
                      );
                    },
                    child: Container(
                      width: 112.r,
                      height: 112.r,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            palette.accent.withValues(alpha: .16),
                            AppColors.gold.withValues(alpha: .16),
                          ],
                        ),
                        border: Border.all(
                          color: palette.accent.withValues(alpha: .35),
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: palette.accent.withValues(alpha: .14),
                            blurRadius: 28.r,
                            offset: Offset(0, 12.h),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Container(
                          width: 76.r,
                          height: 76.r,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: palette.card,
                            border: Border.all(color: palette.border),
                          ),
                          child: Icon(
                            widget.icon,
                            size: 36.r,
                            color: palette.accent,
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 22.h),
                  Text(
                    widget.featureTitle,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.onboardingTitle(
                      context,
                    ).copyWith(fontSize: 25.sp),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    strings.comingSoonTitle,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.fieldLabel(context).copyWith(
                      color: palette.accent,
                      fontSize: 15.sp,
                    ),
                  ),
                  SizedBox(height: 10.h),
                  Text(
                    widget.description ?? strings.comingSoonSubtitle,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.caption(
                      context,
                    ).copyWith(fontSize: 14.sp, height: 1.7),
                  ),
                  if (widget.highlights.isNotEmpty) ...[
                    SizedBox(height: 20.h),
                    Wrap(
                      spacing: 8.w,
                      runSpacing: 8.h,
                      alignment: WrapAlignment.center,
                      children: [
                        for (final item in widget.highlights)
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 12.w,
                              vertical: 8.h,
                            ),
                            decoration: BoxDecoration(
                              color: palette.card,
                              borderRadius: BorderRadius.circular(14.r),
                              border: Border.all(color: palette.border),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  SolarIconsBold.checkCircle,
                                  size: 15.r,
                                  color: AppColors.success,
                                ),
                                SizedBox(width: 6.w),
                                Text(
                                  item,
                                  style: AppTextStyles.caption(context)
                                      .copyWith(
                                        color: palette.text,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 12.sp,
                                      ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ],
                  if (widget.onAction != null) ...[
                    SizedBox(height: 26.h),
                    AppButton(
                      label: widget.actionLabel ?? strings.comingSoonBackHome,
                      onPressed: widget.onAction,
                      width: 220.w,
                      height: 50.h,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
