import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/const/app_text_styles.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/localization/home_strings.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/responsive_extension.dart';
import '../../data/models/badge_model.dart';
import '../../logic/home_cubit.dart';
import '../../logic/home_state.dart';
import 'home_card.dart';
import 'home_ui.dart';

class HomeBadgeCard extends StatelessWidget {
  const HomeBadgeCard({super.key, required this.onAll});

  final VoidCallback onAll;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final palette = context.colors;

    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        final badges = state.data.badges;
        final latest = badges.isEmpty ? null : BadgeModel.byId(badges.last);

        return HomeCard(
          onTap: onAll,
          child: Row(
            children: [
              Container(
                width: 54.r,
                height: 54.r,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: palette.gold.withValues(alpha: 0.22),
                ),
                child: Icon(
                  latest?.icon ?? Icons.lock_outline_rounded,
                  size: 28.r,
                  color: latest == null ? palette.hint : palette.gold,
                ),
              ),
              SizedBox(width: 14.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (latest != null)
                      Text(
                        strings.lastBadge,
                        style: AppTextStyles.caption(context).copyWith(
                          fontSize: 11.sp,
                          color: palette.accent,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    Text(
                      latest == null
                          ? strings.noBadgesTitle
                          : strings.badgeTitle(latest.id),
                      style: AppTextStyles.cardTitle(
                        context,
                      ).copyWith(fontSize: 18.sp),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      latest == null
                          ? strings.noBadgesHint
                          : strings.badgeDesc(latest.id),
                      style: AppTextStyles.caption(
                        context,
                      ).copyWith(fontSize: 12.sp, height: 1.5),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              HomePill(label: strings.allBadges, onTap: onAll),
            ],
          ),
        );
      },
    );
  }
}
