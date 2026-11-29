import 'package:flutter/material.dart';

import '../../../../core/const/app_text_styles.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/localization/main_strings.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/responsive_extension.dart';
import '../../data/models/main_tab_model.dart';

class MainTabPlaceholder extends StatelessWidget {
  const MainTabPlaceholder({super.key, required this.tab});

  final MainTabModel tab;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = context.strings;

    return Center(
      child: Padding(
        padding: EdgeInsets.fromLTRB(24.w, 24.h, 24.w, 110.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 84.r,
              height: 84.r,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: palette.card.withValues(alpha: 0.7),
                border: Border.all(color: palette.border),
              ),
              child: Icon(tab.activeIcon, size: 36.r, color: palette.accent),
            ),
            SizedBox(height: 20.h),
            Text(
              tab.label(strings),
              textAlign: TextAlign.center,
              style: AppTextStyles.cardTitle(context),
            ),
            SizedBox(height: 8.h),
            Text(
              strings.comingSoon,
              textAlign: TextAlign.center,
              style: AppTextStyles.caption(context),
            ),
          ],
        ),
      ),
    );
  }
}
