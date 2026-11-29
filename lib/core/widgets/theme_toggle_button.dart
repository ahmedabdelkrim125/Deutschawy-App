import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:solar_icons/solar_icons.dart';

import '../theme/app_palette.dart';
import '../theme/theme_cubit.dart';
import '../utils/responsive_extension.dart';
import 'app_circle_button.dart';

class ThemeToggleButton extends StatelessWidget {
  const ThemeToggleButton({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;

    return BlocBuilder<ThemeCubit, ThemeMode>(
      builder: (context, mode) {
        final isDark = mode == ThemeMode.dark;

        return AppCircleButton(
          onTap: () => context.read<ThemeCubit>().toggle(),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 350),
            transitionBuilder: (child, animation) {
              return RotationTransition(
                turns: Tween<double>(begin: 0.75, end: 1).animate(animation),
                child: FadeTransition(opacity: animation, child: child),
              );
            },
            child: Icon(
              isDark ? SolarIconsOutline.sun : SolarIconsOutline.moon,
              key: ValueKey<bool>(isDark),
              size: 22.r,
              color: palette.text,
            ),
          ),
        );
      },
    );
  }
}
