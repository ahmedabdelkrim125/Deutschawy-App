import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../../../../core/const/app_text_styles.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/localization/home_strings.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/responsive_extension.dart';
import '../../data/models/vocab_word.dart';
import '../../logic/home_cubit.dart';
import '../../logic/home_state.dart';
import 'home_card.dart';
import 'home_ui.dart';

class HomeVocabCard extends StatefulWidget {
  const HomeVocabCard({super.key});

  @override
  State<HomeVocabCard> createState() => _HomeVocabCardState();
}

class _HomeVocabCardState extends State<HomeVocabCard> {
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
    final cubit = context.read<HomeCubit>();

    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        final left = cubit.wordsLeftToReview;
        final finished = left <= 0;
        final word = cubit.currentWord;

        return HomeCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                strings.wordsToReview(left),
                style: AppTextStyles.caption(context).copyWith(fontSize: 12.sp),
              ),
              SizedBox(height: 10.h),
              if (finished) ...[
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 8.h),
                  child: Text(
                    strings.allWordsKnown,
                    style: AppTextStyles.cardTitle(context),
                  ),
                ),
                SizedBox(height: 10.h),
                HomeButton(
                  label: strings.startOver,
                  icon: Icons.refresh_rounded,
                  onTap: cubit.resetWords,
                ),
              ] else ...[
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 280),
                  transitionBuilder: (child, a) => FadeTransition(
                    opacity: a,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.12),
                        end: Offset.zero,
                      ).animate(a),
                      child: child,
                    ),
                  ),
                  child: Row(
                    key: ValueKey(word.id),
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Directionality(
                              textDirection: TextDirection.ltr,
                              child: Text(
                                word.full,
                                style: AppTextStyles.appName(
                                  context,
                                ).copyWith(fontSize: 32.sp, height: 1.2),
                              ),
                            ),
                            SizedBox(height: 6.h),
                            Row(
                              children: [
                                Flexible(
                                  child: Directionality(
                                    textDirection: TextDirection.ltr,
                                    child: Text(
                                      word.example,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTextStyles.caption(
                                        context,
                                      ).copyWith(fontSize: 13.sp),
                                    ),
                                  ),
                                ),
                                SizedBox(width: 8.w),
                                Text(
                                  word.meaning(strings.code),
                                  style: AppTextStyles.fieldLabel(context)
                                      .copyWith(
                                        fontSize: 13.sp,
                                        color: palette.accent,
                                      ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Tooltip(
                        message: strings.listen,
                        child: Material(
                          color: palette.primary,
                          shape: const CircleBorder(),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: () => _speak(word),
                            child: SizedBox(
                              width: 52.r,
                              height: 52.r,
                              child: Icon(
                                _speaking
                                    ? Icons.graphic_eq_rounded
                                    : Icons.volume_up_rounded,
                                size: 24.r,
                                color: palette.onPrimary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 16.h),
                Row(
                  children: [
                    Expanded(
                      child: HomeButton(
                        label: strings.iKnowIt,
                        onTap: () {
                          _tts?.stop();
                          cubit.answerWord(known: true);
                        },
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: HomeButton(
                        label: strings.stillLearning,
                        filled: false,
                        onTap: () {
                          _tts?.stop();
                          cubit.answerWord(known: false);
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
