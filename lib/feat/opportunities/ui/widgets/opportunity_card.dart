import 'package:flutter/material.dart';
import 'package:solar_icons/solar_icons.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/const/app_text_styles.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/localization/main_strings.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/responsive_extension.dart';
import '../../data/models/opportunity_model.dart';

class OpportunityCard extends StatelessWidget {
  const OpportunityCard({super.key, required this.item});

  final OpportunityModel item;

  static Future<void> _open(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  static String _initial(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return '?';
    return String.fromCharCode(trimmed.runes.first);
  }

  static String _date(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day.$month.${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = context.strings;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final days = item.daysAgo(DateTime.now());
    final source = item.kind == OpportunityKind.ausbildung
        ? strings.sourceBa
        : strings.sourceRemotive;
    final letter = _initial(
      item.company.trim().isEmpty ? item.title : item.company,
    );

    return GestureDetector(
      onTap: () => _open(item.url),
      child: Container(
        margin: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
        padding: EdgeInsets.all(16.r),
        decoration: BoxDecoration(
          color: palette.card.withValues(alpha: isDark ? 0.72 : 0.86),
          borderRadius: BorderRadius.circular(22.r),
          border: Border.all(color: palette.border),
          boxShadow: [
            BoxShadow(
              color: palette.text.withValues(alpha: isDark ? 0.18 : 0.06),
              blurRadius: 20.r,
              offset: Offset(0, 8.h),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44.r,
                  height: 44.r,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14.r),
                    color: palette.accent.withValues(alpha: 0.12),
                  ),
                  child: Text(
                    letter.toUpperCase(),
                    style: AppTextStyles.cardTitle(
                      context,
                    ).copyWith(color: palette.accent, fontSize: 18.sp),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.cardTitle(
                          context,
                        ).copyWith(fontSize: 16.sp, height: 1.35),
                      ),
                      if (item.company.isNotEmpty) ...[
                        SizedBox(height: 2.h),
                        Text(
                          item.company,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.caption(context),
                        ),
                      ],
                    ],
                  ),
                ),
                SizedBox(width: 8.w),
                Icon(
                  rtl
                      ? SolarIconsOutline.altArrowLeft
                      : SolarIconsOutline.altArrowRight,
                  size: 20.r,
                  color: palette.textSecondary,
                ),
              ],
            ),
            SizedBox(height: 12.h),
            Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              children: [
                _Meta(icon: SolarIconsOutline.mapPoint, text: item.location),
                if (days != null)
                  _Meta(
                    icon: SolarIconsOutline.calendar,
                    text: strings.daysAgo(days),
                  ),
                if (item.startDate != null)
                  _Meta(
                    icon: SolarIconsOutline.clockCircle,
                    text: strings.startsOn(_date(item.startDate!)),
                  ),
                for (final tag in item.tags) _Tag(text: tag),
              ],
            ),
            SizedBox(height: 10.h),
            Text(
              strings.sourceLabel(source),
              style: AppTextStyles.caption(
                context,
              ).copyWith(fontSize: 11.sp, color: palette.hint),
            ),
          ],
        ),
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16.r, color: palette.textSecondary),
        SizedBox(width: 4.w),
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.caption(context).copyWith(fontSize: 12.sp),
          ),
        ),
      ],
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: palette.gold.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(100.r),
      ),
      child: Text(
        text,
        style: AppTextStyles.caption(
          context,
        ).copyWith(fontSize: 11.sp, color: palette.text),
      ),
    );
  }
}
