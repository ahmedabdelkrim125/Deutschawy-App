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

class BadgesSheet extends StatelessWidget {
  const BadgesSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = context.strings;

    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(strings.allBadges, style: AppTextStyles.cardTitle(context)),
            SizedBox(height: 16.h),
            for (final badge in BadgeModel.all)
              Builder(
                builder: (context) {
                  final unlocked = state.data.badges.contains(badge.id);
                  return Container(
                    margin: EdgeInsets.only(bottom: 10.h),
                    padding: EdgeInsets.all(14.r),
                    decoration: BoxDecoration(
                      color: palette.fieldFill,
                      borderRadius: BorderRadius.circular(18.r),
                      border: Border.all(color: palette.border),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 48.r,
                          height: 48.r,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: unlocked
                                ? palette.gold.withValues(alpha: 0.22)
                                : palette.border,
                          ),
                          child: Icon(
                            unlocked ? badge.icon : Icons.lock_rounded,
                            size: 24.r,
                            color: unlocked ? palette.gold : palette.hint,
                          ),
                        ),
                        SizedBox(width: 14.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                strings.badgeTitle(badge.id),
                                style: AppTextStyles.cardTitle(context)
                                    .copyWith(
                                      fontSize: 16.sp,
                                      color: unlocked
                                          ? palette.text
                                          : palette.hint,
                                    ),
                              ),
                              SizedBox(height: 2.h),
                              Text(
                                strings.badgeDesc(badge.id),
                                style: AppTextStyles.caption(
                                  context,
                                ).copyWith(fontSize: 12.sp),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
          ],
        );
      },
    );
  }
}
