import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../../core/const/app_text_styles.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/localization/main_strings.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/utils/responsive_extension.dart';
import '../../vocabulary/data/models/vocab_entry.dart';
import '../../vocabulary/logic/vocab_cubit.dart';
import '../../vocabulary/logic/vocab_state.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key, required this.onOpenWords});

  final VoidCallback onOpenWords;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = context.strings;

    return Scaffold(
      backgroundColor: palette.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: context.adaptiveMaxContentWidth,
            ),
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(12.w, 12.h, 20.w, 14.h),
                  child: Row(
                    children: [
                      BackButton(
                        color: palette.text,
                        onPressed: () => Navigator.maybePop(context),
                      ),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              strings.notificationsTitle,
                              style: AppTextStyles.cardTitle(context),
                            ),
                            SizedBox(height: 2.h),
                            Text(
                              strings.notificationsSubtitle,
                              style: AppTextStyles.caption(context),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 42.r,
                        height: 42.r,
                        decoration: BoxDecoration(
                          color: palette.accent.withValues(alpha: .10),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          SolarIconsOutline.bell,
                          color: palette.accent,
                          size: 21.r,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: BlocBuilder<VocabCubit, VocabState>(
                    builder: (context, state) {
                      final now = DateTime.now();
                      final reminders =
                          state.entries
                              .where(
                                (entry) =>
                                    entry.reminderEveryMinutes > 0 &&
                                    entry.nextReminderAt != null,
                              )
                              .toList()
                            ..sort(
                              (a, b) => _nextReminderAt(
                                a,
                                now,
                              ).compareTo(_nextReminderAt(b, now)),
                            );

                      if (state.loading && state.entries.isEmpty) {
                        return Center(
                          child: CircularProgressIndicator(
                            color: palette.accent,
                          ),
                        );
                      }
                      if (reminders.isEmpty) {
                        return _EmptyReminders(onOpenWords: onOpenWords);
                      }

                      return ListView(
                        physics: const BouncingScrollPhysics(),
                        padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 28.h),
                        children: [
                          for (var index = 0; index < reminders.length; index++)
                            Padding(
                              padding: EdgeInsets.only(bottom: 12.h),
                              child: _ReminderCard(
                                entry: reminders[index],
                                nextReminderAt: _nextReminderAt(
                                  reminders[index],
                                  now,
                                ),
                                index: index,
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static DateTime _nextReminderAt(VocabEntry entry, DateTime now) {
    var next = entry.nextReminderAt!;
    final minutes = entry.reminderEveryMinutes;
    if (minutes > 0 && !next.isAfter(now)) {
      final missedPeriods = now.difference(next).inMinutes ~/ minutes + 1;
      next = next.add(Duration(minutes: minutes * missedPeriods));
    }
    return next;
  }
}

class _ReminderCard extends StatelessWidget {
  const _ReminderCard({
    required this.entry,
    required this.nextReminderAt,
    required this.index,
  });

  final VocabEntry entry;
  final DateTime nextReminderAt;
  final int index;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = context.strings;
    final materialStrings = MaterialLocalizations.of(context);
    final date = materialStrings.formatMediumDate(nextReminderAt);
    final time = materialStrings.formatTimeOfDay(
      TimeOfDay.fromDateTime(nextReminderAt),
    );

    return TweenAnimationBuilder<double>(
      key: ValueKey(entry.id),
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 220 + index.clamp(0, 6) * 35),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, (1 - value) * 10.h),
          child: child,
        ),
      ),
      child: Container(
        padding: EdgeInsets.all(16.r),
        decoration: BoxDecoration(
          color: palette.card,
          borderRadius: BorderRadius.circular(22.r),
          border: Border.all(color: palette.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: .035),
              blurRadius: 16.r,
              offset: Offset(0, 6.h),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 42.r,
                  height: 42.r,
                  decoration: BoxDecoration(
                    color: palette.accent.withValues(alpha: .10),
                    borderRadius: BorderRadius.circular(14.r),
                  ),
                  child: Icon(
                    SolarIconsOutline.bell,
                    color: palette.accent,
                    size: 21.r,
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Text(
                    entry.text,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.fieldLabel(
                      context,
                    ).copyWith(fontSize: 16.sp),
                  ),
                ),
                SizedBox(width: 8.w),
                Icon(
                  SolarIconsOutline.clockCircle,
                  color: palette.textSecondary,
                  size: 19.r,
                ),
              ],
            ),
            SizedBox(height: 14.h),
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
              decoration: BoxDecoration(
                color: palette.surface,
                borderRadius: BorderRadius.circular(14.r),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${strings.notificationsNext}: $date · $time',
                      style: AppTextStyles.caption(context),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    strings.notificationIntervalMinutes(
                      entry.reminderEveryMinutes,
                    ),
                    style: AppTextStyles.fieldLabel(
                      context,
                    ).copyWith(color: palette.accent, fontSize: 12.sp),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyReminders extends StatelessWidget {
  const _EmptyReminders({required this.onOpenWords});

  final VoidCallback onOpenWords;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = context.strings;
    return Center(
      child: Padding(
        padding: EdgeInsets.all(28.r),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 76.r,
              height: 76.r,
              decoration: BoxDecoration(
                color: palette.accent.withValues(alpha: .10),
                shape: BoxShape.circle,
              ),
              child: Icon(
                SolarIconsOutline.bell,
                color: palette.accent,
                size: 36.r,
              ),
            ),
            SizedBox(height: 18.h),
            Text(
              strings.notificationsEmptyTitle,
              textAlign: TextAlign.center,
              style: AppTextStyles.cardTitle(context),
            ),
            SizedBox(height: 8.h),
            Text(
              strings.notificationsEmptyHint,
              textAlign: TextAlign.center,
              style: AppTextStyles.caption(context),
            ),
            SizedBox(height: 20.h),
            FilledButton.icon(
              onPressed: () async {
                await Navigator.maybePop(context);
                onOpenWords();
              },
              style: FilledButton.styleFrom(
                backgroundColor: palette.accent,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 12.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15.r),
                ),
              ),
              icon: Icon(SolarIconsOutline.book, size: 19.r),
              label: Text(strings.notificationsOpenWords),
            ),
          ],
        ),
      ),
    );
  }
}
