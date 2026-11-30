import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/const/app_text_styles.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/localization/home_strings.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/responsive_extension.dart';
import '../../../../core/widgets/language_button.dart';
import '../../../../core/widgets/theme_toggle_button.dart';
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
                        ).copyWith(fontSize: 22.sp),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        strings.greetSub,
                        style: AppTextStyles.caption(context),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(width: 10.w),
              const LanguageButton(),
              SizedBox(width: 10.w),
              const ThemeToggleButton(),
            ],
          ),
        );
      },
    );
  }
}
