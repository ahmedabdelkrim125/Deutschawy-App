import 'package:flutter/material.dart';

import '../const/app_colors.dart';

Color _mix(Color a, Color b, double t) => Color.lerp(a, b, t)!;

@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.background,
    required this.surface,
    required this.card,
    required this.text,
    required this.textSecondary,
    required this.hint,
    required this.border,
    required this.fieldFill,
    required this.primary,
    required this.onPrimary,
    required this.accent,
    required this.link,
    required this.error,
    required this.gold,
    required this.scrim,
  });

  final Color background;
  final Color surface;
  final Color card;
  final Color text;
  final Color textSecondary;
  final Color hint;
  final Color border;
  final Color fieldFill;
  final Color primary;
  final Color onPrimary;
  final Color accent;
  final Color link;
  final Color error;
  final Color gold;
  final Color scrim;

  static const AppPalette light = AppPalette(
    background: AppColors.cream,
    surface: AppColors.creamDeep,
    card: Colors.white,
    text: Color(0xFF17171A),
    textSecondary: Color(0xFF6A665D),
    hint: Color(0xFF9C978B),
    border: Color(0xFFE8E0D0),
    fieldFill: Color(0xFFF6F1E6),
    primary: AppColors.ink,
    onPrimary: AppColors.cream,
    accent: AppColors.red,
    link: AppColors.red,
    error: AppColors.error,
    gold: AppColors.gold,
    scrim: Color(0x00000000),
  );

  static const AppPalette dark = AppPalette(
    background: Color(0xFF0F0F12),
    surface: Color(0xFF17171B),
    card: Color(0xFF1E1E24),
    text: Color(0xFFF4F1EA),
    textSecondary: Color(0xFFA7A39A),
    hint: Color(0xFF77736B),
    border: Color(0xFF2E2E36),
    fieldFill: Color(0xFF1A1A1F),
    primary: AppColors.gold,
    onPrimary: AppColors.ink,
    accent: AppColors.redLight,
    link: AppColors.redLight,
    error: Color(0xFFFF6B6F),
    gold: AppColors.gold,
    scrim: Color(0xC70F0F12),
  );

  @override
  AppPalette copyWith({
    Color? background,
    Color? surface,
    Color? card,
    Color? text,
    Color? textSecondary,
    Color? hint,
    Color? border,
    Color? fieldFill,
    Color? primary,
    Color? onPrimary,
    Color? accent,
    Color? link,
    Color? error,
    Color? gold,
    Color? scrim,
  }) {
    return AppPalette(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      card: card ?? this.card,
      text: text ?? this.text,
      textSecondary: textSecondary ?? this.textSecondary,
      hint: hint ?? this.hint,
      border: border ?? this.border,
      fieldFill: fieldFill ?? this.fieldFill,
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      accent: accent ?? this.accent,
      link: link ?? this.link,
      error: error ?? this.error,
      gold: gold ?? this.gold,
      scrim: scrim ?? this.scrim,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      background: _mix(background, other.background, t),
      surface: _mix(surface, other.surface, t),
      card: _mix(card, other.card, t),
      text: _mix(text, other.text, t),
      textSecondary: _mix(textSecondary, other.textSecondary, t),
      hint: _mix(hint, other.hint, t),
      border: _mix(border, other.border, t),
      fieldFill: _mix(fieldFill, other.fieldFill, t),
      primary: _mix(primary, other.primary, t),
      onPrimary: _mix(onPrimary, other.onPrimary, t),
      accent: _mix(accent, other.accent, t),
      link: _mix(link, other.link, t),
      error: _mix(error, other.error, t),
      gold: _mix(gold, other.gold, t),
      scrim: _mix(scrim, other.scrim, t),
    );
  }
}

extension AppPaletteContext on BuildContext {
  AppPalette get colors => Theme.of(this).extension<AppPalette>()!;
}
