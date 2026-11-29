import 'package:flutter/material.dart';

import '../../../../core/const/app_colors.dart';
import '../../../../core/const/app_text_styles.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/responsive_extension.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/drawn_check.dart';

Future<void> showAccountCreatedDialog(
  BuildContext context, {
  required VoidCallback onContinue,
}) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: false,
    barrierLabel: '',
    barrierColor: Colors.black.withValues(alpha: 0.55),
    transitionDuration: const Duration(milliseconds: 450),
    pageBuilder: (context, animation, secondaryAnimation) {
      return PopScope(
        canPop: false,
        child: _AccountCreatedCard(onContinue: onContinue),
      );
    },
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutBack,
        reverseCurve: Curves.easeIn,
      );

      return FadeTransition(
        opacity: animation,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.85, end: 1).animate(curved),
          child: child,
        ),
      );
    },
  );
}

class _AccountCreatedCard extends StatelessWidget {
  const _AccountCreatedCard({required this.onContinue});

  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = context.strings;
    final light = Theme.of(context).brightness == Brightness.light;

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 28.w),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Material(
            type: MaterialType.transparency,
            child: Container(
              padding: EdgeInsets.fromLTRB(24.w, 32.h, 24.w, 24.h),
              decoration: BoxDecoration(
                color: palette.card,
                borderRadius: BorderRadius.circular(28.r),
                border: Border.all(color: palette.border),
                boxShadow: light
                    ? [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.08),
                          blurRadius: 30,
                          offset: const Offset(0, 14),
                        ),
                      ]
                    : null,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DrawnCheck(size: 104.r, color: AppColors.success),
                  SizedBox(height: 24.h),
                  Text(
                    strings.accountCreatedTitle,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.onboardingTitle(
                      context,
                    ).copyWith(fontSize: 22.sp),
                  ),
                  SizedBox(height: 10.h),
                  Text(
                    strings.accountCreatedSubtitle,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.onboardingSubtitle(context),
                  ),
                  SizedBox(height: 28.h),
                  AppButton(
                    label: strings.startLearning,
                    onPressed: onContinue,
                    showShadow: light,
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
