import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/const/app_images.dart';
import '../../../../core/const/app_text_styles.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/localization/home_strings.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/responsive_extension.dart';
import '../../logic/home_cubit.dart';
import '../../logic/home_state.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key});

  Future<void> _editName(BuildContext context, String current) async {
    final strings = context.strings;
    final palette = context.colors;
    final cubit = context.read<HomeCubit>();
    final controller = TextEditingController(text: current);

    final value = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: palette.card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22.r),
        ),
        title: Text(
          strings.nameDialogTitle,
          style: AppTextStyles.cardTitle(dialogContext),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 20,
          textInputAction: TextInputAction.done,
          style: AppTextStyles.fieldText(dialogContext),
          onSubmitted: (v) => Navigator.pop(dialogContext, v),
          decoration: InputDecoration(
            hintText: strings.nameHint,
            hintStyle: AppTextStyles.fieldHint(dialogContext),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(
              strings.cancel,
              style: AppTextStyles.link(
                dialogContext,
              ).copyWith(color: palette.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, controller.text),
            child: Text(strings.save, style: AppTextStyles.link(dialogContext)),
          ),
        ],
      ),
    );
    controller.dispose();
    if (value != null) await cubit.setName(value);
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final palette = context.colors;

    return BlocBuilder<HomeCubit, HomeState>(
      buildWhen: (a, b) => a.data.name != b.data.name,
      builder: (context, state) {
        final name = state.data.name.isEmpty
            ? strings.defaultName
            : state.data.name;

        return Padding(
          padding: EdgeInsets.fromLTRB(20.w, 14.h, 20.w, 18.h),
          child: Row(
            children: [
              Container(
                width: 56.r,
                height: 56.r,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: palette.accent.withValues(alpha: .10),
                  border: Border.all(
                    color: palette.accent.withValues(alpha: .2),
                  ),
                ),
                child: ClipOval(
                  child: Image.asset(
                    AppImages.homeAvatar,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Center(
                      child: Text(
                        name.substring(0, 1).toUpperCase(),
                        style: AppTextStyles.onboardingTitle(
                          context,
                        ).copyWith(color: palette.accent, fontSize: 23.sp),
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _editName(context, state.data.name),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        strings.greeting(name),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.onboardingTitle(
                          context,
                        ).copyWith(fontSize: 24.sp),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        strings.greetSub,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.caption(
                          context,
                        ).copyWith(fontSize: 14.sp),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(width: 6.w),
              Opacity(
                opacity: .8,
                child: Image.asset(
                  AppImages.homeTower,
                  width: 48.r,
                  height: 60.r,
                  fit: BoxFit.contain,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
