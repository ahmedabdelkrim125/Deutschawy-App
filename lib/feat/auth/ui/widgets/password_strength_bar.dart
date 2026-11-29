import 'package:flutter/material.dart';

import '../../../../core/const/app_colors.dart';
import '../../../../core/const/app_text_styles.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/responsive_extension.dart';

class PasswordStrengthBar extends StatelessWidget {
  const PasswordStrengthBar({super.key, required this.controller});

  final TextEditingController controller;

  static int level(String value) {
    if (value.isEmpty) return 0;
    var points = 0;
    if (value.length >= 8) points++;
    if (RegExp(r'[a-z]').hasMatch(value) && RegExp(r'[A-Z]').hasMatch(value)) {
      points++;
    }
    if (RegExp(r'\d').hasMatch(value)) points++;
    if (RegExp(r'[^\w\s]').hasMatch(value)) points++;
    return points < 1 ? 1 : points;
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = context.strings;

    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        final current = level(value.text);
        final color = switch (current) {
          1 => palette.error,
          4 => AppColors.success,
          _ => palette.gold,
        };
        final label = switch (current) {
          1 => strings.strengthWeak,
          4 => strings.strengthStrong,
          _ => strings.strengthMedium,
        };

        return AnimatedSize(
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: current == 0
              ? const SizedBox(width: double.infinity)
              : Padding(
                  padding: EdgeInsets.only(top: 12.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        spacing: 6.w,
                        children: [
                          for (var i = 1; i <= 4; i++)
                            Expanded(
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 300),
                                curve: Curves.easeOutCubic,
                                height: 5.h,
                                decoration: BoxDecoration(
                                  color: i <= current ? color : palette.border,
                                  borderRadius: BorderRadius.circular(10.r),
                                ),
                              ),
                            ),
                        ],
                      ),
                      SizedBox(height: 8.h),
                      Row(
                        children: [
                          Text(
                            strings.passwordStrength,
                            style: AppTextStyles.fieldError(
                              context,
                            ).copyWith(color: palette.textSecondary),
                          ),
                          const Spacer(),
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 250),
                            child: Text(
                              label,
                              key: ValueKey<String>(label),
                              style: AppTextStyles.fieldError(context).copyWith(
                                color: color,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
        );
      },
    );
  }
}
