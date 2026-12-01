import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../../core/const/app_images.dart';
import '../../../core/const/app_text_styles.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/localization/home_strings.dart';
import '../../../core/localization/main_strings.dart';
import '../../../core/localization/locale_cubit.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/theme_cubit.dart';
import '../../../core/utils/responsive_extension.dart';
import '../../courses/logic/courses_cubit.dart';
import '../../courses/logic/courses_state.dart';
import '../../home/logic/home_cubit.dart';
import '../../home/logic/home_state.dart';
import '../../vocabulary/logic/vocab_cubit.dart';
import '../../vocabulary/logic/vocab_state.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        bottom: false,
        child: AdaptiveContentWrapper(
          child: ListView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 130.h),
            children: [
              Text(
                strings.profileTitle,
                style: AppTextStyles.cardTitle(
                  context,
                ).copyWith(fontSize: 24.sp),
              ),
              SizedBox(height: 4.h),
              Text(
                strings.profileSubtitle,
                style: AppTextStyles.caption(context),
              ),
              SizedBox(height: 18.h),
              const _ProfileIdentityCard(),
              SizedBox(height: 22.h),
              _SectionHeading(title: strings.profileProgress),
              SizedBox(height: 10.h),
              const _ProfileMetrics(),
              SizedBox(height: 22.h),
              _SectionHeading(title: strings.profileSettings),
              SizedBox(height: 10.h),
              const _AppearanceSection(),
              SizedBox(height: 12.h),
              const _LanguageSection(),
              SizedBox(height: 12.h),
              const _FeedbackCard(),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileIdentityCard extends StatelessWidget {
  const _ProfileIdentityCard();

  Future<void> _editName(BuildContext context, String current) async {
    final strings = context.strings;
    final palette = context.colors;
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
          onSubmitted: (value) => Navigator.pop(dialogContext, value),
          decoration: InputDecoration(
            hintText: strings.nameHint,
            hintStyle: AppTextStyles.fieldHint(dialogContext),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(strings.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, controller.text),
            child: Text(strings.save),
          ),
        ],
      ),
    );
    controller.dispose();
    if (value != null && context.mounted) {
      await context.read<HomeCubit>().setName(value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final palette = context.colors;

    return BlocBuilder<HomeCubit, HomeState>(
      buildWhen: (previous, current) =>
          previous.data.name != current.data.name ||
          previous.loaded != current.loaded,
      builder: (context, state) {
        final name = state.data.name.isEmpty
            ? strings.defaultName
            : state.data.name;
        return Container(
          padding: EdgeInsets.all(16.r),
          decoration: BoxDecoration(
            color: palette.card,
            borderRadius: BorderRadius.circular(26.r),
            border: Border.all(color: palette.border),
          ),
          child: Row(
            children: [
              Container(
                width: 70.r,
                height: 70.r,
                decoration: BoxDecoration(
                  color: palette.accent.withValues(alpha: .10),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: palette.accent.withValues(alpha: .18),
                  ),
                ),
                child: ClipOval(
                  child: Image.asset(
                    AppImages.homeAvatar,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Icon(
                      SolarIconsOutline.userCircle,
                      size: 38.r,
                      color: palette.accent,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 14.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.onboardingTitle(
                        context,
                      ).copyWith(fontSize: 20.sp),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      strings.profileEditName,
                      style: AppTextStyles.caption(
                        context,
                      ).copyWith(color: palette.textSecondary),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => _editName(context, state.data.name),
                tooltip: strings.profileEditName,
                icon: Icon(
                  SolarIconsOutline.pen,
                  color: palette.accent,
                  size: 21.r,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ProfileMetrics extends StatelessWidget {
  const _ProfileMetrics();

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, homeState) => BlocBuilder<CoursesCubit, CoursesState>(
        builder: (context, coursesState) => BlocBuilder<VocabCubit, VocabState>(
          builder: (context, vocabState) {
            final now = DateTime.now();
            final lessons = coursesState.courses.fold<int>(
              0,
              (sum, course) => sum + course.completedLessons,
            );
            final totalMinutes = homeState.data.minutesByDay.values.fold<int>(
              0,
              (sum, minutes) => sum + minutes,
            );
            final metrics = [
              _Metric(
                icon: SolarIconsBold.fire,
                value: strings.statStreakValue(homeState.data.streakAt(now)),
                label: strings.statStreak,
                color: const Color(0xFFFF7A3D),
              ),
              _Metric(
                icon: SolarIconsOutline.copy,
                value: vocabState.loading && vocabState.entries.isEmpty
                    ? '—'
                    : strings.n(vocabState.entries.length),
                label: strings.statWordsLabel,
                color: context.colors.accent,
              ),
              _Metric(
                icon: SolarIconsOutline.checkCircle,
                value: strings.n(lessons),
                label: strings.profileLessons,
                color: const Color(0xFF3B9B74),
              ),
              _Metric(
                icon: SolarIconsOutline.clockCircle,
                value: strings.hours(totalMinutes / 60),
                label: strings.profileStudyHours,
                color: const Color(0xFF5579C6),
              ),
            ];

            return LayoutBuilder(
              builder: (context, constraints) {
                final gap = 10.w;
                final width = (constraints.maxWidth - gap) / 2;
                return Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: [
                    for (final metric in metrics)
                      SizedBox(width: width, child: metric),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(22.r),
        border: Border.all(color: palette.border),
      ),
      child: Row(
        children: [
          Container(
            width: 42.r,
            height: 42.r,
            decoration: BoxDecoration(
              color: color.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(14.r),
            ),
            child: Icon(icon, size: 22.r, color: color),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.fieldLabel(
                    context,
                  ).copyWith(fontSize: 17.sp),
                ),
                SizedBox(height: 2.h),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption(
                    context,
                  ).copyWith(fontSize: 11.sp),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AppearanceSection extends StatelessWidget {
  const _AppearanceSection();

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    return _SettingsPanel(
      icon: SolarIconsOutline.sun2,
      title: strings.profileAppearance,
      subtitle: strings.profileAppearanceHint,
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, mode) => Wrap(
          spacing: 8.w,
          runSpacing: 8.h,
          children: [
            _PreferenceChip(
              label: strings.themeLight,
              icon: SolarIconsOutline.sun2,
              selected: mode == ThemeMode.light,
              onSelected: () => unawaited(
                context.read<ThemeCubit>().setMode(ThemeMode.light),
              ),
            ),
            _PreferenceChip(
              label: strings.themeDark,
              icon: SolarIconsOutline.moon,
              selected: mode == ThemeMode.dark,
              onSelected: () =>
                  unawaited(context.read<ThemeCubit>().setMode(ThemeMode.dark)),
            ),
            _PreferenceChip(
              label: strings.themeSystem,
              icon: SolarIconsOutline.monitor,
              selected: mode == ThemeMode.system,
              onSelected: () => unawaited(
                context.read<ThemeCubit>().setMode(ThemeMode.system),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LanguageSection extends StatelessWidget {
  const _LanguageSection();

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    return _SettingsPanel(
      icon: SolarIconsOutline.global,
      title: strings.profileLanguage,
      subtitle: strings.profileLanguageHint,
      child: BlocBuilder<LocaleCubit, Locale>(
        builder: (context, locale) => Wrap(
          spacing: 8.w,
          runSpacing: 8.h,
          children: [
            for (final code in AppStrings.codes)
              _PreferenceChip(
                label: AppStrings.languageName(code),
                selected: locale.languageCode == code,
                onSelected: () =>
                    unawaited(context.read<LocaleCubit>().setLanguage(code)),
              ),
          ],
        ),
      ),
    );
  }
}

class _PreferenceChip extends StatelessWidget {
  const _PreferenceChip({
    required this.label,
    required this.selected,
    required this.onSelected,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    return ChoiceChip(
      label: Text(label),
      avatar: icon == null ? null : Icon(icon, size: 17.r),
      selected: selected,
      onSelected: (_) => onSelected(),
      selectedColor: palette.accent.withValues(alpha: .14),
      side: BorderSide(color: selected ? palette.accent : palette.border),
      labelStyle: AppTextStyles.fieldLabel(
        context,
      ).copyWith(color: selected ? palette.accent : palette.text),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.r)),
    );
  }
}

class _SettingsPanel extends StatelessWidget {
  const _SettingsPanel({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(22.r),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 22.r, color: palette.accent),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(title, style: AppTextStyles.fieldLabel(context)),
              ),
            ],
          ),
          SizedBox(height: 4.h),
          Text(subtitle, style: AppTextStyles.caption(context)),
          SizedBox(height: 12.h),
          child,
        ],
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: Text(title, style: AppTextStyles.cardTitle(context)),
  );
}

class _FeedbackCard extends StatelessWidget {
  const _FeedbackCard();

  Future<void> _showSetupMessage(BuildContext context) {
    final strings = context.strings;
    final palette = context.colors;
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: palette.card,
        surfaceTintColor: Colors.transparent,
        title: Text(
          strings.profileFeedbackSetup,
          style: AppTextStyles.cardTitle(dialogContext),
        ),
        content: Text(
          strings.profileFeedbackNotSent,
          style: AppTextStyles.caption(dialogContext),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(strings.cancel),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final palette = context.colors;
    return Material(
      color: palette.card,
      borderRadius: BorderRadius.circular(22.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(22.r),
        onTap: () => _showSetupMessage(context),
        child: Container(
          padding: EdgeInsets.all(16.r),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22.r),
            border: Border.all(color: palette.border),
          ),
          child: Row(
            children: [
              Container(
                width: 46.r,
                height: 46.r,
                decoration: BoxDecoration(
                  color: palette.accent.withValues(alpha: .10),
                  borderRadius: BorderRadius.circular(15.r),
                ),
                child: Icon(
                  SolarIconsOutline.chatRoundDots,
                  color: palette.accent,
                  size: 24.r,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strings.profileFeedback,
                      style: AppTextStyles.fieldLabel(context),
                    ),
                    SizedBox(height: 3.h),
                    Text(
                      strings.profileFeedbackHint,
                      style: AppTextStyles.caption(context),
                    ),
                  ],
                ),
              ),
              Icon(
                SolarIconsOutline.altArrowRight,
                size: 20.r,
                color: palette.hint,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
