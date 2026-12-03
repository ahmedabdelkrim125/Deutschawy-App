import 'package:flutter/material.dart';

import '../../../../core/const/app_colors.dart';
import '../../../../core/const/app_text_styles.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/theme/app_palette.dart';
import '../../data/models/word_card.dart';
import '../../logic/word_game_state.dart';
import '../word_game_strings.dart';
import 'german_word_text.dart';

class SessionSummary extends StatelessWidget {
  const SessionSummary({
    super.key,
    required this.state,
    required this.strings,
    required this.onListen,
    required this.onPlayAgain,
    required this.onBack,
  });

  final WordGameState state;
  final AppStrings strings;
  final ValueChanged<String> onListen;
  final VoidCallback onPlayAgain;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final outOfLives = state.lives <= 0;
    final percent = (state.accuracy * 100).round();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
      children: [
        TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: 1),
          duration: const Duration(milliseconds: 700),
          curve: Curves.elasticOut,
          builder: (context, value, child) =>
              Transform.scale(scale: value, child: child),
          child: Text(
            outOfLives ? '💔' : '🏆',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 72),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          WordGameStrings.text(
            strings,
            outOfLives ? 'summaryOver' : 'summaryDone',
          ),
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: AppTextStyles.font,
            fontSize: 26,
            fontWeight: FontWeight.w800,
            color: palette.text,
          ),
        ),
        const SizedBox(height: 22),
        Row(
          children: [
            _Stat(
              label: WordGameStrings.text(strings, 'score'),
              value: '${state.score}',
              color: AppColors.goldDeep,
            ),
            const SizedBox(width: 10),
            _Stat(
              label: WordGameStrings.text(strings, 'accuracy'),
              value: '$percent%',
              color: AppColors.success,
            ),
            const SizedBox(width: 10),
            _Stat(
              label: WordGameStrings.text(strings, 'bestCombo'),
              value: '🔥 ${state.bestCombo}',
              color: AppColors.red,
            ),
          ],
        ),
        const SizedBox(height: 14),
        _Banner(
          text:
              '${WordGameStrings.text(strings, 'newWords')}: ${state.learnedIds.length}',
        ),
        if (state.missed.isNotEmpty) ...[
          const SizedBox(height: 22),
          Text(
            WordGameStrings.text(strings, 'toReview'),
            style: TextStyle(
              fontFamily: AppTextStyles.font,
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: palette.textSecondary,
            ),
          ),
          const SizedBox(height: 10),
          for (final word in state.missed)
            _MissedRow(word: word, onListen: () => onListen(word.german)),
        ],
        const SizedBox(height: 26),
        FilledButton(
          onPressed: onPlayAgain,
          style: FilledButton.styleFrom(
            backgroundColor: palette.primary,
            foregroundColor: palette.onPrimary,
            minimumSize: const Size.fromHeight(54),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
          ),
          child: Text(
            WordGameStrings.text(strings, 'playAgain'),
            style: const TextStyle(
              fontFamily: AppTextStyles.font,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(height: 10),
        TextButton(
          onPressed: onBack,
          child: Text(
            WordGameStrings.text(strings, 'back'),
            style: TextStyle(
              fontFamily: AppTextStyles.font,
              fontWeight: FontWeight.w700,
              color: palette.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, required this.color});

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 6),
        decoration: BoxDecoration(
          color: palette.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: palette.border),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontFamily: AppTextStyles.font,
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppTextStyles.font,
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: palette.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.gold.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontFamily: AppTextStyles.font,
          fontSize: 14,
          fontWeight: FontWeight.w800,
          color: AppColors.goldDeep,
        ),
      ),
    );
  }
}

class _MissedRow extends StatelessWidget {
  const _MissedRow({required this.word, required this.onListen});

  final WordCard word;
  final VoidCallback onListen;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: palette.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: GermanWordText(
                word: word,
                fontSize: 18,
                color: palette.text,
              ),
            ),
          ),
          Text(
            word.arabic,
            style: TextStyle(
              fontFamily: AppTextStyles.font,
              fontSize: 14,
              color: palette.textSecondary,
            ),
          ),
          IconButton(
            onPressed: onListen,
            icon: const Icon(Icons.volume_up_rounded, color: AppColors.goldDeep),
          ),
        ],
      ),
    );
  }
}
