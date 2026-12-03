import 'package:flutter/material.dart';

import '../../../../core/const/app_colors.dart';
import '../../../../core/const/app_text_styles.dart';
import '../../../../core/theme/app_palette.dart';
import '../../logic/word_game_state.dart';

class GameHud extends StatelessWidget {
  const GameHud({super.key, required this.state, required this.onClose});

  final WordGameState state;
  final VoidCallback onClose;

  double get _progress {
    if (state.total == 0) return 0;
    var remaining = 0.0;
    for (final card in state.queue) {
      remaining += card.stage == CardStage.recall && card.wasFresh ? 0.5 : 1.0;
    }
    final value = 1 - remaining / state.total;
    if (value < 0) return 0;
    if (value > 1) return 1;
    return value;
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 16, 0),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                onPressed: onClose,
                icon: Icon(Icons.close_rounded, color: palette.text),
              ),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween<double>(end: _progress),
                    duration: const Duration(milliseconds: 450),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, _) => LinearProgressIndicator(
                      value: value,
                      minHeight: 12,
                      backgroundColor: palette.border,
                      valueColor: const AlwaysStoppedAnimation(AppColors.gold),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              _Hearts(lives: state.lives),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _ScoreChip(score: state.score),
              _ComboBadge(combo: state.combo),
            ],
          ),
        ],
      ),
    );
  }
}

class _Hearts extends StatelessWidget {
  const _Hearts({required this.lives});

  final int lives;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.favorite_rounded, color: AppColors.red, size: 22),
        const SizedBox(width: 4),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          transitionBuilder: (child, animation) =>
              ScaleTransition(scale: animation, child: child),
          child: Text(
            '$lives',
            key: ValueKey(lives),
            style: TextStyle(
              fontFamily: AppTextStyles.font,
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: context.colors.text,
            ),
          ),
        ),
      ],
    );
  }
}

class _ScoreChip extends StatelessWidget {
  const _ScoreChip({required this.score});

  final int score;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 12),
      child: TweenAnimationBuilder<int>(
        tween: IntTween(end: score),
        duration: const Duration(milliseconds: 500),
        builder: (context, value, _) => Row(
          children: [
            const Icon(Icons.stars_rounded, color: AppColors.goldDeep, size: 20),
            const SizedBox(width: 6),
            Text(
              '$value',
              style: TextStyle(
                fontFamily: AppTextStyles.font,
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: palette.text,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ComboBadge extends StatelessWidget {
  const _ComboBadge({required this.combo});

  final int combo;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 350),
      transitionBuilder: (child, animation) => ScaleTransition(
        scale: CurvedAnimation(parent: animation, curve: Curves.elasticOut),
        child: FadeTransition(opacity: animation, child: child),
      ),
      child: combo >= 2
          ? Container(
              key: ValueKey(combo),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.red.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '🔥 x$combo',
                style: const TextStyle(
                  fontFamily: AppTextStyles.font,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: AppColors.red,
                ),
              ),
            )
          : const SizedBox(key: ValueKey('none'), height: 28),
    );
  }
}
