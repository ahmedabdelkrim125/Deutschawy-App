import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../../../core/const/app_images.dart';
import '../../../../core/const/app_text_styles.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/localization/home_strings.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/responsive_extension.dart';
import '../../data/models/vocab_word.dart';
import '../../logic/home_cubit.dart';
import '../../logic/home_state.dart';
import 'home_progress_bar.dart';
import 'home_section_title.dart';
import 'home_ui.dart';

class HomeCourses extends StatefulWidget {
  const HomeCourses({
    super.key,
    required this.onAdd,
    required this.onOpen,
    required this.onReview,
  });

  final VoidCallback onAdd;
  final void Function(String courseId) onOpen;
  final VoidCallback onReview;

  @override
  State<HomeCourses> createState() => _HomeCoursesState();
}

class _HomeCoursesState extends State<HomeCourses> {
  static final RegExp _level = RegExp(r'\b([ABC][12])\b');

  FlutterTts? _tts;
  bool _speaking = false;

  Future<void> _speak(VocabWord word) async {
    final strings = context.strings;
    try {
      final tts = _tts ??= FlutterTts();
      tts.setCompletionHandler(() {
        if (mounted) setState(() => _speaking = false);
      });
      tts.setErrorHandler((_) {
        if (mounted) setState(() => _speaking = false);
      });
      await tts.setLanguage('de-DE');
      await tts.setSpeechRate(0.42);
      await tts.stop();
      if (mounted) setState(() => _speaking = true);
      await tts.speak(word.full);
    } catch (_) {
      if (mounted) {
        setState(() => _speaking = false);
        homeToast(context, strings.ttsFailed);
      }
    }
  }

  @override
  void dispose() {
    _tts?.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final palette = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final radius = BorderRadius.circular(28.r);
    final cubit = context.read<HomeCubit>();

    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        final data = state.data;
        final course = data.continueCourse;
        final hasCourses = data.courses.isNotEmpty;
        final left = cubit.wordsLeftToReview;
        final finished = left <= 0;
        final word = finished ? null : cubit.currentWord;
        final level = course == null
            ? null
            : _level.firstMatch(course.title)?.group(1);

        return Column(
          children: [
            HomeSectionTitle(
              title: strings.myCourses,
              subtitle: hasCourses ? null : strings.noCourses,
              trailing: _AddPill(label: strings.addCourse, onTap: widget.onAdd),
            ),
            Container(
              margin: EdgeInsets.fromLTRB(20.w, 0, 20.w, 14.h),
              decoration: BoxDecoration(
                color: palette.card,
                borderRadius: radius,
                border: Border.all(color: palette.border),
                boxShadow: [
                  BoxShadow(
                    color: palette.text.withValues(alpha: isDark ? 0.18 : 0.05),
                    blurRadius: 20.r,
                    offset: Offset(0, 8.h),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: radius,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final width = constraints.maxWidth;
                    return Stack(
                      children: [
                        PositionedDirectional(
                          end: 0,
                          top: 0,
                          bottom: 0,
                          width: width * 0.44,
                          child: Image.asset(
                            AppImages.homeVocabArt,
                            fit: BoxFit.cover,
                            alignment: Alignment.centerLeft,
                          ),
                        ),
                        if (level != null)
                          PositionedDirectional(
                            end: 16.w,
                            bottom: 14.h,
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 14.w,
                                vertical: 8.h,
                              ),
                              decoration: BoxDecoration(
                                color: palette.card,
                                borderRadius: BorderRadius.circular(100.r),
                                border: Border.all(color: palette.border),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    SolarIconsBold.chart,
                                    size: 16.r,
                                    color: palette.text,
                                  ),
                                  SizedBox(width: 6.w),
                                  Text(
                                    level,
                                    style: AppTextStyles.fieldLabel(
                                      context,
                                    ).copyWith(fontSize: 14.sp),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        Padding(
                          padding: EdgeInsetsDirectional.fromSTEB(
                            16.w,
                            16.h,
                            width * 0.42,
                            16.h,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              InkWell(
                                borderRadius: BorderRadius.circular(100.r),
                                onTap: widget.onReview,
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 12.w,
                                    vertical: 8.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: palette.fieldFill,
                                    borderRadius: BorderRadius.circular(100.r),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        SolarIconsBold.squareAcademicCap,
                                        size: 18.r,
                                        color: palette.text,
                                      ),
                                      SizedBox(width: 6.w),
                                      Flexible(
                                        child: Text(
                                          strings.wordsToReview(left),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppTextStyles.caption(context)
                                              .copyWith(
                                                fontSize: 11.sp,
                                                color: palette.text,
                                              ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              SizedBox(height: 12.h),
                              if (word == null)
                                Text(
                                  strings.allWordsKnown,
                                  style: AppTextStyles.cardTitle(context),
                                )
                              else ...[
                                Row(
                                  children: [
                                    Material(
                                      color: palette.fieldFill,
                                      shape: const CircleBorder(),
                                      child: InkWell(
                                        customBorder: const CircleBorder(),
                                        onTap: () => _speak(word),
                                        child: SizedBox(
                                          width: 38.r,
                                          height: 38.r,
                                          child: Icon(
                                            _speaking
                                                ? SolarIconsBold.volumeLoud
                                                : SolarIconsOutline.volumeLoud,
                                            size: 20.r,
                                            color: palette.text,
                                          ),
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: 10.w),
                                    Flexible(
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Directionality(
                                          textDirection: TextDirection.ltr,
                                          child: Text(
                                            word.full,
                                            style: AppTextStyles.appName(
                                              context,
                                            ).copyWith(fontSize: 28.sp),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 6.h),
                                Text.rich(
                                  TextSpan(
                                    style: AppTextStyles.caption(
                                      context,
                                    ).copyWith(fontSize: 13.sp),
                                    children: [
                                      TextSpan(
                                        text: word.meaning(strings.code),
                                        style: TextStyle(
                                          color: palette.accent,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      TextSpan(
                                        text: ' · \u2066${word.example}\u2069',
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                              if (course != null) ...[
                                SizedBox(height: 12.h),
                                HomeProgressBar(
                                  value: course.progress,
                                  color: palette.gold,
                                  height: 10.h,
                                ),
                                SizedBox(height: 10.h),
                                Row(
                                  children: [
                                    Icon(
                                      SolarIconsOutline.playCircle,
                                      size: 20.r,
                                      color: palette.text,
                                    ),
                                    SizedBox(width: 6.w),
                                    Flexible(
                                      child: Text(
                                        '${strings.remainingPre} ${strings.n(course.remainingLectures)} ${strings.remainingLecturesPost}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTextStyles.fieldLabel(
                                          context,
                                        ).copyWith(fontSize: 13.sp),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                              SizedBox(height: 12.h),
                              HomeButton(
                                label: course != null
                                    ? strings.continueLearning
                                    : strings.addCourse,
                                icon: course != null
                                    ? SolarIconsOutline.altArrowRight
                                    : Icons.add_rounded,
                                pill: true,
                                onTap: course != null
                                    ? () => widget.onOpen(course.id)
                                    : widget.onAdd,
                              ),
                              if (level != null) SizedBox(height: 48.h),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _AddPill extends StatelessWidget {
  const _AddPill({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;

    return Material(
      color: palette.gold.withValues(alpha: 0.28),
      shape: StadiumBorder(
        side: BorderSide(color: palette.gold.withValues(alpha: 0.7)),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.add_rounded, size: 18.r, color: palette.text),
              SizedBox(width: 6.w),
              Text(
                label,
                style: AppTextStyles.fieldLabel(
                  context,
                ).copyWith(fontSize: 13.sp),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
