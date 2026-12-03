import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../../core/const/app_colors.dart';
import '../../../core/const/app_images.dart';
import '../../../core/const/app_text_styles.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/localization/home_strings.dart';
import '../../../core/localization/locale_cubit.dart';
import '../../../core/localization/main_strings.dart';
import '../../../core/notifications/firebase_notification_service.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/supabase/supabase_service.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/theme_cubit.dart';
import '../../../core/utils/responsive_extension.dart';
import '../../../core/widgets/app_skeleton.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../auth/data/auth_service.dart';
import '../../courses/logic/courses_cubit.dart';
import '../../courses/logic/courses_state.dart';
import '../../home/logic/home_cubit.dart';
import '../../home/logic/home_state.dart';
import '../../vocabulary/data/models/vocab_entry.dart';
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
            padding: EdgeInsets.fromLTRB(20.w, 18.h, 20.w, 130.h),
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
              const _ProfileIdentityHeroCard(),
              SizedBox(height: 22.h),
              _SectionHeading(title: strings.profileProgress),
              SizedBox(height: 10.h),
              const _ProfileMetrics(),
              SizedBox(height: 12.h),
              const _MasteryStripCard(),
              SizedBox(height: 22.h),
              _SectionHeading(title: strings.profileNotificationsSection),
              SizedBox(height: 10.h),
              const _NotificationsSection(),
              SizedBox(height: 22.h),
              _SectionHeading(title: strings.profileSettings),
              SizedBox(height: 10.h),
              const _AppearanceSection(),
              SizedBox(height: 12.h),
              const _LanguageSection(),
              SizedBox(height: 12.h),
              const _FeedbackCard(),
              SizedBox(height: 12.h),
              const _AccountSecurityCard(),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileIdentityHeroCard extends StatelessWidget {
  const _ProfileIdentityHeroCard();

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
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        final name = state.data.name.isEmpty
            ? strings.defaultName
            : state.data.name;
        final streak = state.data.streakAt(DateTime.now());
        final badgesCount = state.data.badges.length;

        return Container(
          padding: EdgeInsets.all(18.r),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28.r),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark
                  ? [const Color(0xFF23232C), const Color(0xFF1A1A22)]
                  : [const Color(0xFF1B1B22), const Color(0xFF2B2226)],
            ),
            border: Border.all(
              color: isDark
                  ? palette.border
                  : AppColors.red.withValues(alpha: .28),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.28 : 0.14),
                blurRadius: 22.r,
                offset: Offset(0, 8.h),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 72.r,
                height: 72.r,
                padding: EdgeInsets.all(2.5.r),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [AppColors.red, AppColors.gold],
                  ),
                ),
                child: Container(
                  decoration: const BoxDecoration(
                    color: Color(0xFF1D1D24),
                    shape: BoxShape.circle,
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      AppImages.homeAvatar,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Icon(
                        SolarIconsOutline.userCircle,
                        size: 38.r,
                        color: AppColors.gold,
                      ),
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
                      ).copyWith(fontSize: 21.sp, color: Colors.white),
                    ),
                    SizedBox(height: 6.h),
                    Wrap(
                      spacing: 6.w,
                      runSpacing: 6.h,
                      children: [
                        _HeroMiniBadge(
                          icon: SolarIconsBold.fire,
                          color: const Color(0xFFFF7A3D),
                          label: strings.statStreakValue(streak),
                        ),
                        _HeroMiniBadge(
                          icon: SolarIconsBold.medalStar,
                          color: AppColors.gold,
                          label: '${strings.n(badgesCount)} ${strings.statBadges}',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              Material(
                color: Colors.white.withValues(alpha: .12),
                shape: const CircleBorder(),
                child: IconButton(
                  onPressed: () => _editName(context, state.data.name),
                  tooltip: strings.profileEditName,
                  icon: Icon(
                    SolarIconsOutline.pen,
                    color: Colors.white,
                    size: 20.r,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _HeroMiniBadge extends StatelessWidget {
  const _HeroMiniBadge({
    required this.icon,
    required this.color,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .10),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13.r, color: color),
          SizedBox(width: 4.w),
          Text(
            label,
            style: AppTextStyles.caption(context).copyWith(
              color: Colors.white,
              fontSize: 11.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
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
                icon: SolarIconsBold.copy,
                value: vocabState.loading && vocabState.entries.isEmpty
                    ? '—'
                    : strings.n(vocabState.entries.length),
                label: strings.statWordsLabel,
                color: context.colors.accent,
              ),
              _Metric(
                icon: SolarIconsBold.checkCircle,
                value: strings.n(lessons),
                label: strings.profileLessons,
                color: AppColors.success,
              ),
              _Metric(
                icon: SolarIconsBold.clockCircle,
                value: strings.hours(totalMinutes / 60),
                label: strings.profileStudyHours,
                color: AppColors.info,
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

class _MasteryStripCard extends StatelessWidget {
  const _MasteryStripCard();

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = context.strings;

    return BlocBuilder<VocabCubit, VocabState>(
      builder: (context, state) {
        final total = state.entries.length;
        final mastered = state.countByMastery(VocabMastery.mastered);
        final due = state.dueEntries().length;
        final ratio = total == 0 ? 0.0 : (mastered / total).clamp(0.0, 1.0);

        return Container(
          padding: EdgeInsets.all(16.r),
          decoration: BoxDecoration(
            color: palette.card,
            borderRadius: BorderRadius.circular(22.r),
            border: Border.all(color: palette.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(
                    SolarIconsBold.layersMinimalistic,
                    size: 18.r,
                    color: palette.accent,
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      strings.profileMasteryTitle,
                      style: AppTextStyles.fieldLabel(
                        context,
                      ).copyWith(fontSize: 14.sp),
                    ),
                  ),
                  Text(
                    strings.pct((ratio * 100).round()),
                    style: AppTextStyles.fieldLabel(
                      context,
                    ).copyWith(color: AppColors.success, fontSize: 13.sp),
                  ),
                ],
              ),
              SizedBox(height: 10.h),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: ratio,
                  minHeight: 8.h,
                  backgroundColor: palette.surface,
                  color: AppColors.success,
                ),
              ),
              SizedBox(height: 10.h),
              Row(
                children: [
                  Text(
                    '${strings.profileMasteredWords}: ${strings.n(mastered)}',
                    style: AppTextStyles.caption(
                      context,
                    ).copyWith(color: AppColors.success),
                  ),
                  const Spacer(),
                  Text(
                    '${strings.profileDueWords}: ${strings.n(due)}',
                    style: AppTextStyles.caption(
                      context,
                    ).copyWith(color: palette.accent),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _NotificationsSection extends StatefulWidget {
  const _NotificationsSection();

  @override
  State<_NotificationsSection> createState() => _NotificationsSectionState();
}

class _NotificationsSectionState extends State<_NotificationsSection> {
  final _service = FirebaseNotificationService.instance;
  bool _pushEnabled = true;
  bool _dailyEnabled = false;
  int _dailyHour = 20;
  int _dailyMinute = 0;

  @override
  void initState() {
    super.initState();
    unawaited(_loadSettings());
  }

  Future<void> _loadSettings() async {
    final push = await _service.isPushEnabled();
    final daily = await _service.dailyReminderSettings();
    if (!mounted) return;
    setState(() {
      _pushEnabled = push;
      _dailyEnabled = daily.enabled;
      _dailyHour = daily.hour;
      _dailyMinute = daily.minute;
    });
  }

  Future<void> _togglePush(bool value) async {
    setState(() => _pushEnabled = value);
    await _service.setPushEnabled(value, context.strings.code);
  }

  Future<void> _toggleDaily(bool value) async {
    final locale = context.strings.code;
    if (value) {
      final picked = await showTimePicker(
        context: context,
        initialTime: TimeOfDay(hour: _dailyHour, minute: _dailyMinute),
      );
      if (picked == null || !mounted) return;
      _dailyHour = picked.hour;
      _dailyMinute = picked.minute;
    }
    final ok = await _service.configureDailyReminder(
      enabled: value,
      hour: _dailyHour,
      minute: _dailyMinute,
      localeCode: locale,
    );
    if (!mounted) return;
    setState(() => _dailyEnabled = value && ok);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = context.strings;
    final isFirebaseOnline = _service.isFirebaseReady;
    final timeStr = MaterialLocalizations.of(
      context,
    ).formatTimeOfDay(TimeOfDay(hour: _dailyHour, minute: _dailyMinute));

    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(22.r),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 7.h),
            decoration: BoxDecoration(
              color: (isFirebaseOnline ? AppColors.success : AppColors.goldDeep)
                  .withValues(alpha: .10),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Row(
              children: [
                Icon(
                  SolarIconsBold.bellBing,
                  size: 16.r,
                  color: isFirebaseOnline
                      ? AppColors.success
                      : AppColors.goldDeep,
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    isFirebaseOnline
                        ? strings.notificationsFirebaseOnline
                        : strings.notificationsOfflineReady,
                    style: AppTextStyles.caption(
                      context,
                    ).copyWith(fontSize: 11.sp, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 10.h),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            value: _pushEnabled,
            activeTrackColor: palette.accent,
            onChanged: _togglePush,
            title: Text(
              strings.profilePushTitle,
              style: AppTextStyles.fieldLabel(context),
            ),
            subtitle: Text(
              strings.profilePushHint,
              style: AppTextStyles.caption(context),
            ),
          ),
          Divider(height: 1, color: palette.border),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            value: _dailyEnabled,
            activeTrackColor: palette.accent,
            onChanged: _toggleDaily,
            title: Text(
              strings.profileDailyReminder,
              style: AppTextStyles.fieldLabel(context),
            ),
            subtitle: Text(
              _dailyEnabled
                  ? '${strings.profileDailyReminderHint} · $timeStr'
                  : strings.profileDailyReminderHint,
              style: AppTextStyles.caption(context),
            ),
          ),
          SizedBox(height: 8.h),
          OutlinedButton.icon(
            onPressed: () async {
              await _service.sendTestNotification(localeCode: strings.code);
              if (context.mounted) {
                AppSnackBar.show(context, strings.notificationsTestSent);
              }
            },
            style: OutlinedButton.styleFrom(
              foregroundColor: palette.accent,
              side: BorderSide(color: palette.accent.withValues(alpha: .4)),
              padding: EdgeInsets.symmetric(vertical: 11.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14.r),
              ),
            ),
            icon: Icon(SolarIconsOutline.bellBing, size: 18.r),
            label: Text(strings.profileTestNotif),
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

  Future<void> _openFeedbackSheet(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: context.colors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
      ),
      builder: (_) => const _FirebaseFeedbackSheet(),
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
        onTap: () => _openFeedbackSheet(context),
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

class _FirebaseFeedbackSheet extends StatefulWidget {
  const _FirebaseFeedbackSheet();

  @override
  State<_FirebaseFeedbackSheet> createState() => _FirebaseFeedbackSheetState();
}

class _FirebaseFeedbackSheetState extends State<_FirebaseFeedbackSheet> {
  final _controller = TextEditingController();
  int _rating = 5;
  bool _sending = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _sending) return;
    setState(() => _sending = true);
    final strings = context.strings;
    try {
      await FirebaseNotificationService.instance.submitFeedback(
        message: text,
        rating: _rating,
        localeCode: strings.code,
      );
      if (mounted) {
        Navigator.pop(context);
        AppSnackBar.show(context, strings.profileFeedbackSent);
      }
    } catch (_) {
      if (mounted) {
        Navigator.pop(context);
        AppSnackBar.show(context, strings.profileFeedbackQueued);
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = context.strings;

    return Padding(
      padding: EdgeInsets.only(
        left: 20.w,
        right: 20.w,
        top: 20.h,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 24.h,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    strings.profileFeedback,
                    style: AppTextStyles.cardTitle(context),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(SolarIconsOutline.closeCircle),
                ),
              ],
            ),
            SizedBox(height: 8.h),
            Text(
              strings.profileFeedbackRate,
              style: AppTextStyles.caption(context),
            ),
            SizedBox(height: 8.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var star = 1; star <= 5; star++)
                  IconButton(
                    onPressed: () => setState(() => _rating = star),
                    icon: Icon(
                      star <= _rating
                          ? SolarIconsBold.star
                          : SolarIconsOutline.star,
                      color: star <= _rating ? AppColors.gold : palette.hint,
                      size: 28.r,
                    ),
                  ),
              ],
            ),
            SizedBox(height: 10.h),
            TextField(
              controller: _controller,
              maxLines: 4,
              minLines: 3,
              decoration: InputDecoration(
                hintText: strings.profileFeedbackPlaceholder,
                filled: true,
                fillColor: palette.fieldFill,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16.r),
                ),
              ),
            ),
            SizedBox(height: 16.h),
            SizedBox(
              height: 50.h,
              child: FilledButton(
                onPressed: _sending ? null : _submit,
                style: FilledButton.styleFrom(
                  backgroundColor: palette.accent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15.r),
                  ),
                ),
                child: _sending
                    ? SkeletonLabel(
                        text: strings.profileFeedbackSend,
                        color: Colors.white38,
                      )
                    : Text(strings.profileFeedbackSend),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AccountSecurityCard extends StatefulWidget {
  const _AccountSecurityCard();

  @override
  State<_AccountSecurityCard> createState() => _AccountSecurityCardState();
}

class _AccountSecurityCardState extends State<_AccountSecurityCard> {
  bool _syncing = false;
  bool _signingOut = false;

  Future<void> _syncNow() async {
    if (_syncing) return;
    final strings = context.strings;
    final homeCubit = context.read<HomeCubit>();
    final coursesCubit = context.read<CoursesCubit>();
    final vocabCubit = context.read<VocabCubit>();
    setState(() => _syncing = true);
    try {
      await Future.wait([
        homeCubit.load(),
        coursesCubit.load(),
        vocabCubit.load(strings.code),
      ]);
      if (mounted) {
        AppSnackBar.show(context, strings.syncSuccess);
      }
    } finally {
      if (mounted) setState(() => _syncing = false);
    }
  }

  Future<void> _confirmSignOut() async {
    if (_signingOut) return;
    final strings = context.strings;
    final palette = context.colors;
    var allDevices = false;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          backgroundColor: palette.card,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22.r),
          ),
          title: Text(
            strings.signOutConfirmTitle,
            style: AppTextStyles.cardTitle(dialogContext),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                strings.signOutConfirmMessage,
                style: AppTextStyles.caption(dialogContext),
              ),
              SizedBox(height: 12.h),
              CheckboxListTile(
                value: allDevices,
                onChanged: (value) =>
                    setDialogState(() => allDevices = value ?? false),
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                activeColor: palette.accent,
                title: Text(
                  strings.signOutAllDevices,
                  style: AppTextStyles.caption(dialogContext).copyWith(
                    color: palette.text,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(strings.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: TextButton.styleFrom(foregroundColor: AppColors.red),
              child: Text(strings.signOut),
            ),
          ],
        ),
      ),
    );

    if (confirmed != true || !mounted) return;
    setState(() => _signingOut = true);
    try {
      await AuthService.instance.signOut(allDevices: allDevices);
      if (!mounted) return;
      Navigator.of(
        context,
      ).pushNamedAndRemoveUntil(AppRoutes.auth, (route) => false);
    } finally {
      if (mounted) setState(() => _signingOut = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = SupabaseService.instance.currentUser;
    if (user == null) return const SizedBox.shrink();

    final palette = context.colors;
    final strings = context.strings;

    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(22.r),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 44.r,
                height: 44.r,
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: .12),
                  borderRadius: BorderRadius.circular(14.r),
                ),
                child: Icon(
                  SolarIconsBold.shieldCheck,
                  color: AppColors.success,
                  size: 22.r,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strings.accountSectionTitle,
                      style: AppTextStyles.fieldLabel(context),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      user.email ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.caption(context).copyWith(
                        color: palette.text,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      strings.cloudSynced,
                      style: AppTextStyles.caption(context),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 14.h),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _syncing ? null : _syncNow,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: palette.accent,
                    side: BorderSide(
                      color: palette.accent.withValues(alpha: .4),
                    ),
                    padding: EdgeInsets.symmetric(vertical: 11.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14.r),
                    ),
                  ),
                  icon: _syncing
                      ? SkeletonPill(
                          width: 16,
                          height: 12,
                          color: palette.accent.withValues(alpha: 0.35),
                        )
                      : Icon(SolarIconsOutline.refresh, size: 18.r),
                  label: _syncing
                      ? SkeletonLabel(
                          text: strings.syncNow,
                          color: palette.accent.withValues(alpha: 0.35),
                        )
                      : Text(strings.syncNow),
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _signingOut ? null : _confirmSignOut,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.red,
                    side: BorderSide(
                      color: AppColors.red.withValues(alpha: .4),
                    ),
                    padding: EdgeInsets.symmetric(vertical: 11.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14.r),
                    ),
                  ),
                  icon: _signingOut
                      ? SkeletonPill(
                          width: 16,
                          height: 12,
                          color: AppColors.red.withValues(alpha: 0.35),
                        )
                      : Icon(SolarIconsOutline.logout_2, size: 18.r),
                  label: _signingOut
                      ? SkeletonLabel(
                          text: strings.signOut,
                          color: AppColors.red.withValues(alpha: 0.35),
                        )
                      : Text(strings.signOut),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
