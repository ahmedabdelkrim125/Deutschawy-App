import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../../../core/const/app_colors.dart';
import '../../../../core/const/app_images.dart';
import '../../../../core/const/app_text_styles.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/localization/home_strings.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/responsive_extension.dart';
import 'home_section_title.dart';
import 'home_ui.dart';

class HomeLettersCard extends StatefulWidget {
  const HomeLettersCard({super.key});

  @override
  State<HomeLettersCard> createState() => _HomeLettersCardState();
}

class _HomeLettersCardState extends State<HomeLettersCard> {
  static const List<String> _all = [
    'A',
    'B',
    'C',
    'D',
    'E',
    'F',
    'G',
    'H',
    'I',
    'J',
    'K',
    'L',
    'M',
    'N',
    'O',
    'P',
    'Q',
    'R',
    'S',
    'T',
    'U',
    'V',
    'W',
    'X',
    'Y',
    'Z',
    'Ä',
    'Ö',
    'Ü',
    'ß',
  ];

  FlutterTts? _tts;
  String _selected = 'A';
  bool _expanded = false;

  Future<void> _speak() async {
    final strings = context.strings;
    try {
      final tts = _tts ??= FlutterTts();
      await tts.setLanguage('de-DE');
      await tts.setSpeechRate(0.4);
      await tts.stop();
      await tts.speak(_selected);
    } catch (_) {
      if (mounted) homeToast(context, strings.ttsFailed);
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
    final radius = BorderRadius.circular(26.r);
    final letters = _expanded ? _all : _all.take(6).toList();

    return Column(
      children: [
        HomeSectionTitle(
          title: strings.thisWeek,
          subtitle: strings.lettersSub,
          trailing: Material(
            color: palette.fieldFill,
            shape: StadiumBorder(side: BorderSide(color: palette.border)),
            child: InkWell(
              customBorder: const StadiumBorder(),
              onTap: () => setState(() => _expanded = !_expanded),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      SolarIconsOutline.altArrowLeft,
                      size: 16.r,
                      color: palette.text,
                    ),
                    SizedBox(width: 4.w),
                    Text(
                      strings.allLetters,
                      style: AppTextStyles.fieldLabel(
                        context,
                      ).copyWith(fontSize: 13.sp),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Container(
          margin: EdgeInsets.fromLTRB(20.w, 0, 20.w, 14.h),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(color: palette.border),
            color: palette.card,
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
                      end: 6.w,
                      bottom: 0,
                      width: width * 0.40,
                      child: Image.asset(
                        AppImages.homeLettersArt,
                        fit: BoxFit.contain,
                        alignment: Alignment.bottomLeft,
                      ),
                    ),
                    PositionedDirectional(
                      start: 0,
                      top: 0,
                      child: Image.asset(AppImages.homeTower, height: 120.h),
                    ),
                    Padding(
                      padding: EdgeInsetsDirectional.fromSTEB(
                        16.w,
                        18.h,
                        16.w,
                        16.h,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Padding(
                            padding: EdgeInsetsDirectional.only(
                              end: width * 0.34,
                            ),
                            child: Row(
                              children: [
                                Material(
                                  color: AppColors.gold,
                                  shape: const CircleBorder(),
                                  child: InkWell(
                                    customBorder: const CircleBorder(),
                                    onTap: _speak,
                                    child: SizedBox(
                                      width: 52.r,
                                      height: 52.r,
                                      child: Icon(
                                        SolarIconsBold.play,
                                        size: 22.r,
                                        color: AppColors.ink,
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(width: 12.w),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        strings.letterTitle(_selected),
                                        style:
                                            AppTextStyles.onboardingTitle(
                                              context,
                                            ).copyWith(
                                              fontSize: 24.sp,
                                              height: 1.3,
                                            ),
                                      ),
                                      Text(
                                        strings.letterSub,
                                        style: AppTextStyles.caption(
                                          context,
                                        ).copyWith(fontSize: 12.sp),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: _expanded ? 70.h : 76.h),
                          Padding(
                            padding: EdgeInsetsDirectional.only(
                              start: width * 0.30,
                            ),
                            child: Directionality(
                              textDirection: TextDirection.ltr,
                              child: AnimatedSize(
                                duration: const Duration(milliseconds: 250),
                                curve: Curves.easeOut,
                                alignment: Alignment.topCenter,
                                child: Wrap(
                                  spacing: 6.w,
                                  runSpacing: 6.h,
                                  children: [
                                    for (final letter in letters)
                                      _LetterChip(
                                        letter: letter,
                                        selected: letter == _selected,
                                        onTap: () {
                                          setState(() => _selected = letter);
                                          _speak();
                                        },
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          ),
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
  }
}

class _LetterChip extends StatelessWidget {
  const _LetterChip({
    required this.letter,
    required this.selected,
    required this.onTap,
  });

  final String letter;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;

    return Material(
      color: selected ? AppColors.gold : palette.fieldFill,
      borderRadius: BorderRadius.circular(14.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(14.r),
        onTap: onTap,
        child: Container(
          width: 38.w,
          height: 42.h,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(
              color: selected ? AppColors.gold : palette.border,
            ),
          ),
          child: Text(
            letter,
            style: AppTextStyles.onboardingTitle(context).copyWith(
              fontSize: 17.sp,
              height: 1.2,
              color: selected ? AppColors.ink : palette.text,
            ),
          ),
        ),
      ),
    );
  }
}
