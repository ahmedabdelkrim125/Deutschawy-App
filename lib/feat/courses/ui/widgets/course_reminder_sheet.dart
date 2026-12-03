import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../../../core/const/app_colors.dart';
import '../../../../core/const/app_text_styles.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/responsive_extension.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../data/models/course_track.dart';
import '../../data/repo/course_reminder_service.dart';
import '../course_strings.dart';

Future<CourseReminderConfig?> showCourseReminderSheet(
  BuildContext context, {
  required CourseTrack course,
  CourseReminderConfig? existing,
}) {
  return showModalBottomSheet<CourseReminderConfig>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: context.colors.card,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
    ),
    builder: (_) => _CourseReminderSheet(course: course, existing: existing),
  );
}

class _CourseReminderSheet extends StatefulWidget {
  const _CourseReminderSheet({required this.course, this.existing});

  final CourseTrack course;
  final CourseReminderConfig? existing;

  @override
  State<_CourseReminderSheet> createState() => _CourseReminderSheetState();
}

class _CourseReminderSheetState extends State<_CourseReminderSheet> {
  late TimeOfDay _time = TimeOfDay(
    hour: widget.existing?.hour ?? 20,
    minute: widget.existing?.minute ?? 0,
  );
  late CourseReminderFrequency _frequency =
      widget.existing?.frequency ?? CourseReminderFrequency.daily;
  late int _customMinutes = widget.existing?.intervalMinutes ?? 30;
  bool _saving = false;
  bool _sendingNow = false;

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time,
    );
    if (picked != null && mounted) {
      HapticFeedback.selectionClick();
      setState(() => _time = picked);
    }
  }

  Future<void> _save({required bool enabled}) async {
    if (_saving) return;
    final strings = CourseStrings.of(context);
    setState(() => _saving = true);
    try {
      final config = CourseReminderConfig(
        courseId: widget.course.id,
        courseTitle: widget.course.title,
        enabled: enabled,
        hour: _time.hour,
        minute: _time.minute,
        frequency: _frequency,
        intervalMinutes: _customMinutes,
      );
      final ok = await CourseReminderService.instance.saveAndSchedule(
        config,
        localeCode: strings.code,
      );
      if (!mounted) return;
      if (!ok && enabled) {
        AppSnackBar.show(context, strings.reminderPermissionDenied);
        return;
      }
      AppSnackBar.show(
        context,
        enabled ? strings.reminderSavedToast : strings.reminderDisabledToast,
      );
      Navigator.of(context).pop(config);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _sendNow() async {
    if (_sendingNow) return;
    final strings = CourseStrings.of(context);
    HapticFeedback.lightImpact();
    setState(() => _sendingNow = true);
    try {
      await CourseReminderService.instance.sendNow(
        courseId: widget.course.id,
        courseTitle: widget.course.title,
        localeCode: strings.code,
      );
      if (!mounted) return;
      AppSnackBar.show(context, strings.reminderSentNowToast);
    } finally {
      if (mounted) setState(() => _sendingNow = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = CourseStrings.of(context);
    final formattedTime = MaterialLocalizations.of(context).formatTimeOfDay(_time);
    final wasEnabled = widget.existing?.enabled ?? false;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20.w,
        14.h,
        20.w,
        MediaQuery.viewInsetsOf(context).bottom + 24.h,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 42.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: palette.border,
                  borderRadius: BorderRadius.circular(9.r),
                ),
              ),
            ),
            SizedBox(height: 16.h),
            Row(
              children: [
                Container(
                  width: 48.r,
                  height: 48.r,
                  decoration: BoxDecoration(
                    color: palette.accent.withValues(alpha: .12),
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: Icon(
                    SolarIconsBold.bellBing,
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
                        strings.reminderSetTitle,
                        style: AppTextStyles.cardTitle(context),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        widget.course.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.caption(context).copyWith(
                          color: palette.accent,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: Icon(
                    SolarIconsOutline.closeCircle,
                    color: palette.textSecondary,
                  ),
                ),
              ],
            ),
            SizedBox(height: 8.h),
            Text(
              strings.reminderSetSubtitle,
              style: AppTextStyles.caption(context),
            ),
            SizedBox(height: 16.h),
            Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              children: [
                _FreqChip(
                  label: strings.reminderDaily,
                  selected: _frequency == CourseReminderFrequency.daily,
                  onTap: () => setState(
                    () => _frequency = CourseReminderFrequency.daily,
                  ),
                ),
                _FreqChip(
                  label: strings.reminderEvery2Days,
                  selected: _frequency == CourseReminderFrequency.every2Days,
                  onTap: () => setState(
                    () => _frequency = CourseReminderFrequency.every2Days,
                  ),
                ),
                _FreqChip(
                  label: strings.reminderWeekly,
                  selected: _frequency == CourseReminderFrequency.weekly,
                  onTap: () => setState(
                    () => _frequency = CourseReminderFrequency.weekly,
                  ),
                ),
                _FreqChip(
                  label: strings.reminderCustomMinutes,
                  selected:
                      _frequency == CourseReminderFrequency.customMinutes,
                  onTap: () => setState(
                    () => _frequency = CourseReminderFrequency.customMinutes,
                  ),
                ),
              ],
            ),
            SizedBox(height: 16.h),
            if (_frequency == CourseReminderFrequency.customMinutes)
              Container(
                padding: EdgeInsets.all(14.r),
                decoration: BoxDecoration(
                  color: palette.surface,
                  borderRadius: BorderRadius.circular(18.r),
                  border: Border.all(color: palette.border),
                ),
                child: Wrap(
                  spacing: 8.w,
                  runSpacing: 8.h,
                  children: [
                    for (final mins in const [15, 30, 60, 120, 240])
                      ChoiceChip(
                        label: Text('$mins ${strings.minutesShort}'),
                        selected: _customMinutes == mins,
                        onSelected: (_) =>
                            setState(() => _customMinutes = mins),
                        selectedColor: palette.accent.withValues(alpha: .14),
                      ),
                  ],
                ),
              )
            else
              Material(
                color: palette.surface,
                borderRadius: BorderRadius.circular(18.r),
                child: InkWell(
                  borderRadius: BorderRadius.circular(18.r),
                  onTap: _pickTime,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 14.h,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18.r),
                      border: Border.all(color: palette.border),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          SolarIconsOutline.clockCircle,
                          color: palette.accent,
                          size: 22.r,
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: Text(
                            strings.reminderPickTime,
                            style: AppTextStyles.fieldLabel(context),
                          ),
                        ),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 12.w,
                            vertical: 6.h,
                          ),
                          decoration: BoxDecoration(
                            color: palette.accent.withValues(alpha: .12),
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Text(
                            formattedTime,
                            style: AppTextStyles.fieldLabel(context).copyWith(
                              color: palette.accent,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            SizedBox(height: 16.h),
            AppButton(
              label: strings.reminderSave,
              isLoading: _saving,
              leadingIcon: SolarIconsBold.bell,
              onPressed: () => _save(enabled: true),
            ),
            SizedBox(height: 10.h),
            AppButton(
              label: strings.reminderSendNow,
              variant: AppButtonVariant.soft,
              isLoading: _sendingNow,
              leadingIcon: SolarIconsOutline.plain,
              backgroundColor: AppColors.gold.withValues(alpha: .16),
              foregroundColor:
                  Theme.of(context).brightness == Brightness.dark
                  ? AppColors.gold
                  : AppColors.ink,
              showShadow: false,
              onPressed: _sendNow,
            ),
            if (wasEnabled) ...[
              SizedBox(height: 8.h),
              TextButton(
                onPressed: _saving ? null : () => _save(enabled: false),
                child: Text(
                  strings.reminderDisable,
                  style: AppTextStyles.link(context).copyWith(
                    color: palette.error,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _FreqChip extends StatelessWidget {
  const _FreqChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      showCheckmark: false,
      selectedColor: palette.accent.withValues(alpha: .14),
      backgroundColor: palette.surface,
      side: BorderSide(color: selected ? palette.accent : palette.border),
      labelStyle: AppTextStyles.caption(context).copyWith(
        color: selected ? palette.accent : palette.text,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
      ),
    );
  }
}
