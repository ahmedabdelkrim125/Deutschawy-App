import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/const/app_colors.dart';
import '../../../../core/const/app_images.dart';
import '../../../../core/const/app_text_styles.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/responsive_extension.dart';

/// Displays a creative animated login dialog featuring a [Row] with a
/// dual-orbital German tricolor spinning ring and live rotating status hints.
Future<void> showAuthLoadingDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    barrierColor: Colors.black.withValues(alpha: 0.58),
    builder: (_) => const PopScope(
      canPop: false,
      child: _CreativeAuthLoadingDialog(),
    ),
  );
}

class _CreativeAuthLoadingDialog extends StatefulWidget {
  const _CreativeAuthLoadingDialog();

  @override
  State<_CreativeAuthLoadingDialog> createState() =>
      _CreativeAuthLoadingDialogState();
}

class _CreativeAuthLoadingDialogState extends State<_CreativeAuthLoadingDialog>
    with TickerProviderStateMixin {
  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1700),
  )..repeat();

  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat(reverse: true);

  int _hintIndex = 0;

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 1400), _cycleHint);
  }

  void _cycleHint() {
    if (!mounted) return;
    setState(() => _hintIndex = (_hintIndex + 1) % 3);
    Future<void>.delayed(const Duration(milliseconds: 1800), _cycleHint);
  }

  @override
  void dispose() {
    _spin.dispose();
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = context.strings;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hints = [
      strings.loggingInHint1,
      strings.loggingInHint2,
      strings.loggingInHint3,
    ];

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: EdgeInsets.symmetric(horizontal: 24.w),
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.88, end: 1),
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutBack,
        builder: (context, scale, child) => Transform.scale(
          scale: scale,
          child: child,
        ),
        child: Container(
          padding: EdgeInsets.all(3.r),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28.r),
            gradient: LinearGradient(
              begin: AlignmentDirectional.topStart,
              end: AlignmentDirectional.bottomEnd,
              colors: [
                AppColors.ink.withValues(alpha: isDark ? 0.9 : 0.18),
                palette.accent.withValues(alpha: 0.65),
                AppColors.gold.withValues(alpha: 0.75),
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: palette.accent.withValues(alpha: 0.24),
                blurRadius: 34,
                offset: const Offset(0, 14),
              ),
            ],
          ),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
            decoration: BoxDecoration(
              color: palette.card,
              borderRadius: BorderRadius.circular(25.r),
            ),
            child: Row(
              children: [
                RepaintBoundary(
                  child: SizedBox(
                    width: 68.r,
                    height: 68.r,
                    child: AnimatedBuilder(
                      animation: Listenable.merge([_spin, _pulse]),
                      builder: (context, child) {
                        final glow = 0.20 + (_pulse.value * 0.22);
                        return Stack(
                          alignment: Alignment.center,
                          children: [
                            Container(
                              width: 62.r + (_pulse.value * 6.r),
                              height: 62.r + (_pulse.value * 6.r),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: palette.accent.withValues(alpha: glow * 0.45),
                              ),
                            ),
                            CustomPaint(
                              size: Size.square(64.r),
                              painter: _OrbitalSpinnerPainter(
                                progress: _spin.value,
                                trackColor: palette.border,
                                primaryColor: palette.accent,
                                secondaryColor: AppColors.gold,
                                inkColor: isDark ? Colors.white : AppColors.ink,
                              ),
                            ),
                            Transform.scale(
                              scale: 0.94 + (_pulse.value * 0.08),
                              child: child,
                            ),
                          ],
                        );
                      },
                      child: Container(
                        width: 38.r,
                        height: 38.r,
                        padding: EdgeInsets.all(6.r),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isDark ? const Color(0xFF26262F) : Colors.white,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.08),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                        child: Image.asset(
                          AppImages.logo,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 16.w),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              strings.loggingIn,
                              style: AppTextStyles.cardTitle(context).copyWith(
                                fontSize: 17.sp,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 5.h),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 280),
                        transitionBuilder: (child, anim) => FadeTransition(
                          opacity: anim,
                          child: SlideTransition(
                            position: Tween<Offset>(
                              begin: const Offset(0, 0.25),
                              end: Offset.zero,
                            ).animate(anim),
                            child: child,
                          ),
                        ),
                        child: Align(
                          key: ValueKey(_hintIndex),
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            hints[_hintIndex],
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.caption(context).copyWith(
                              fontSize: 12.5.sp,
                              height: 1.45,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 10.h),
                      _TricolorWaveDots(controller: _spin),
                    ],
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

class _TricolorWaveDots extends StatelessWidget {
  const _TricolorWaveDots({required this.controller});

  final Animation<double> controller;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = [
      isDark ? Colors.white : AppColors.ink,
      AppColors.red,
      AppColors.gold,
    ];

    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < 3; i++) ...[
              if (i > 0) SizedBox(width: 6.w),
              Transform.translate(
                offset: Offset(
                  0,
                  -math.sin((controller.value * 2 * math.pi) + (i * 1.1))
                          .clamp(0.0, 1.0) *
                      4.h,
                ),
                child: Container(
                  width: 16.w,
                  height: 4.5.h,
                  decoration: BoxDecoration(
                    color: colors[i],
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _OrbitalSpinnerPainter extends CustomPainter {
  _OrbitalSpinnerPainter({
    required this.progress,
    required this.trackColor,
    required this.primaryColor,
    required this.secondaryColor,
    required this.inkColor,
  });

  final double progress;
  final Color trackColor;
  final Color primaryColor;
  final Color secondaryColor;
  final Color inkColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = (size.width / 2) - 3;
    final innerRadius = outerRadius - 6.5;

    final trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..color = trackColor.withValues(alpha: 0.45);
    canvas.drawCircle(center, outerRadius, trackPaint);

    final angle = progress * 2 * math.pi;

    final redArc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.6
      ..strokeCap = StrokeCap.round
      ..color = primaryColor;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: outerRadius),
      angle,
      math.pi * 0.85,
      false,
      redArc,
    );

    final goldArc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round
      ..color = secondaryColor;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: outerRadius),
      angle + math.pi,
      math.pi * 0.55,
      false,
      goldArc,
    );

    final innerArc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..color = inkColor.withValues(alpha: 0.72);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: innerRadius),
      -angle * 1.4,
      math.pi * 0.9,
      false,
      innerArc,
    );
  }

  @override
  bool shouldRepaint(_OrbitalSpinnerPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
