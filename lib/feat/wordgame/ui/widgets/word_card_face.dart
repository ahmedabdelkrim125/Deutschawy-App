import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/const/app_colors.dart';
import '../../../../core/const/app_text_styles.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../vocabulary/data/vocab_answer_checker.dart';
import '../../data/models/word_category.dart';
import '../../logic/word_game_state.dart';
import '../word_game_strings.dart';
import 'diff_text.dart';
import 'german_word_text.dart';

class WordCardFace extends StatelessWidget {
  const WordCardFace({
    super.key,
    required this.card,
    required this.feedback,
    required this.check,
    required this.hintLevel,
    required this.strings,
    required this.onListen,
  });

  final SessionCard card;
  final AnswerFeedback feedback;
  final VocabCheckResult? check;
  final int hintLevel;
  final AppStrings strings;
  final VoidCallback onListen;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final word = card.word;
    final category = WordCategory.byKey(word.category);
    final learn = card.stage == CardStage.learn;

    return Container(
      constraints: const BoxConstraints(maxWidth: 380, minHeight: 300),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: palette.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x26000000),
            blurRadius: 28,
            offset: Offset(0, 14),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const _FlagStripe(),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    _Chip(
                      label:
                          '${category?.emoji ?? ''} ${category?.name(strings.code) ?? ''}',
                      color: palette.textSecondary,
                      background: palette.surface,
                    ),
                    const Spacer(),
                    _Chip(
                      label: WordGameStrings.text(
                        strings,
                        learn ? 'stageLearn' : 'stageRecall',
                      ),
                      color: learn ? AppColors.goldDeep : AppColors.red,
                      background: (learn ? AppColors.gold : AppColors.red)
                          .withValues(alpha: 0.14),
                    ),
                  ],
                ),
                const SizedBox(height: 26),
                Text(
                  word.arabic,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: AppTextStyles.font,
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    height: 1.35,
                    color: palette.text,
                  ),
                ),
                const SizedBox(height: 22),
                _Body(
                  card: card,
                  feedback: feedback,
                  check: check,
                  hintLevel: hintLevel,
                  strings: strings,
                  onListen: onListen,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({
    required this.card,
    required this.feedback,
    required this.check,
    required this.hintLevel,
    required this.strings,
    required this.onListen,
  });

  final SessionCard card;
  final AnswerFeedback feedback;
  final VocabCheckResult? check;
  final int hintLevel;
  final AppStrings strings;
  final VoidCallback onListen;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final word = card.word;
    final learn = card.stage == CardStage.learn;
    final result = check;

    if (feedback == AnswerFeedback.wrong && result != null) {
      return Column(
        children: [
          Text(
            WordGameStrings.text(strings, 'wrongTitle'),
            style: _label(AppColors.error),
          ),
          const SizedBox(height: 14),
          _Labeled(
            label: WordGameStrings.text(strings, 'yourAnswer'),
            child: DiffText(
              chars: result.actualDiff,
              baseColor: palette.textSecondary,
              fontSize: 22,
              isExpected: false,
            ),
          ),
          const SizedBox(height: 12),
          _Labeled(
            label: WordGameStrings.text(strings, 'correctAnswer'),
            child: DiffText(
              chars: result.expectedDiff,
              baseColor: palette.text,
              fontSize: 26,
              isExpected: true,
            ),
          ),
          const SizedBox(height: 8),
          _ListenButton(onTap: onListen),
        ],
      );
    }

    if (feedback == AnswerFeedback.correct) {
      return Column(
        children: [
          const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 34),
          const SizedBox(height: 8),
          GermanWordText(word: word, fontSize: 30, color: palette.text),
        ],
      );
    }

    if (learn) {
      return Column(
        children: [
          GermanWordText(word: word, fontSize: 32, color: palette.text),
          const SizedBox(height: 10),
          _ListenButton(onTap: onListen),
          const SizedBox(height: 6),
          Text(
            WordGameStrings.text(strings, 'copyIt'),
            textAlign: TextAlign.center,
            style: _label(palette.textSecondary),
          ),
        ],
      );
    }

    return Column(
      children: [
        Text(
          hintMask(word.german, hintLevel),
          textAlign: TextAlign.center,
          textDirection: TextDirection.ltr,
          style: TextStyle(
            fontFamily: AppTextStyles.font,
            fontSize: 26,
            fontWeight: FontWeight.w700,
            letterSpacing: 2,
            color: palette.hint,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          WordGameStrings.text(strings, 'typeIt'),
          style: _label(palette.textSecondary),
        ),
      ],
    );
  }

  TextStyle _label(Color color) => TextStyle(
    fontFamily: AppTextStyles.font,
    fontSize: 13,
    fontWeight: FontWeight.w700,
    color: color,
  );
}

class _Labeled extends StatelessWidget {
  const _Labeled({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            fontFamily: AppTextStyles.font,
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: palette.hint,
          ),
        ),
        const SizedBox(height: 2),
        child,
      ],
    );
  }
}

class _ListenButton extends StatelessWidget {
  const _ListenButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.gold.withValues(alpha: 0.18),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: const Padding(
          padding: EdgeInsets.all(10),
          child: Icon(Icons.volume_up_rounded, color: AppColors.goldDeep, size: 24),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.color,
    required this.background,
  });

  final String label;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: AppTextStyles.font,
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}

class _FlagStripe extends StatelessWidget {
  const _FlagStripe();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 6,
      child: Row(
        textDirection: TextDirection.ltr,
        children: [
          Expanded(child: ColoredBox(color: AppColors.ink, child: SizedBox.expand())),
          Expanded(child: ColoredBox(color: AppColors.red, child: SizedBox.expand())),
          Expanded(child: ColoredBox(color: AppColors.gold, child: SizedBox.expand())),
        ],
      ),
    );
  }
}
