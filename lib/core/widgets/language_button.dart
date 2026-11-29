import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:solar_icons/solar_icons.dart';

import '../const/app_text_styles.dart';
import '../localization/app_strings.dart';
import '../localization/locale_cubit.dart';
import '../theme/app_palette.dart';
import '../utils/responsive_extension.dart';
import 'app_circle_button.dart';

class LanguageButton extends StatelessWidget {
  const LanguageButton({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final current = Localizations.localeOf(context).languageCode;

    return PopupMenuButton<String>(
      tooltip: context.strings.language,
      offset: Offset(0, 52.r),
      color: palette.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18.r),
        side: BorderSide(color: palette.border),
      ),
      onSelected: (code) => context.read<LocaleCubit>().setLanguage(code),
      itemBuilder: (context) => [
        for (final code in AppStrings.codes)
          PopupMenuItem<String>(
            value: code,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    AppStrings.languageName(code),
                    style: AppTextStyles.menuItem(context),
                  ),
                ),
                if (code == current)
                  Icon(
                    SolarIconsOutline.checkCircle,
                    size: 20.r,
                    color: palette.accent,
                  ),
              ],
            ),
          ),
      ],
      child: AppCircleButton(
        child: Icon(SolarIconsOutline.global, size: 22.r, color: palette.text),
      ),
    );
  }
}
