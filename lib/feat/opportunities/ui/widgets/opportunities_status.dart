import 'package:flutter/material.dart';

import '../../../../core/const/app_text_styles.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/localization/main_strings.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/responsive_extension.dart';
import '../../../../core/widgets/app_button.dart';

class OpportunitiesSkeleton extends StatefulWidget {
  const OpportunitiesSkeleton({super.key});

  @override
  State<OpportunitiesSkeleton> createState() => _OpportunitiesSkeletonState();
}

class _OpportunitiesSkeletonState extends State<OpportunitiesSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;

    return AnimatedBuilder(
      animation: _pulse,
      builder: (context, _) {
        final opacity = 0.35 + 0.45 * Curves.easeInOut.transform(_pulse.value);

        return Opacity(
          opacity: opacity,
          child: Column(
            children: [
              for (var i = 0; i < 5; i++)
                Container(
                  height: 128.h,
                  margin: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                  decoration: BoxDecoration(
                    color: palette.card.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(22.r),
                    border: Border.all(color: palette.border),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class OpportunitiesMessage extends StatelessWidget {
  const OpportunitiesMessage({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.onRetry,
  });

  final IconData icon;
  final String title;
  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = context.strings;

    return Padding(
      padding: EdgeInsets.fromLTRB(32.w, 40.h, 32.w, 0),
      child: Column(
        children: [
          Container(
            width: 76.r,
            height: 76.r,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: palette.card.withValues(alpha: 0.7),
              border: Border.all(color: palette.border),
            ),
            child: Icon(icon, size: 32.r, color: palette.accent),
          ),
          SizedBox(height: 18.h),
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppTextStyles.cardTitle(context),
          ),
          SizedBox(height: 8.h),
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppTextStyles.caption(context).copyWith(height: 1.6),
          ),
          if (onRetry != null) ...[
            SizedBox(height: 20.h),
            AppButton(
              label: strings.retry,
              onPressed: onRetry,
              variant: AppButtonVariant.outlined,
              width: 180.w,
              height: 48.h,
              showShadow: false,
            ),
          ],
        ],
      ),
    );
  }
}
