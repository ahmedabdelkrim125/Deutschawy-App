import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../core/const/app_colors.dart';
import '../../../core/const/app_text_styles.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/utils/responsive_extension.dart';
import '../data/models/word_category.dart';
import '../data/word_game_repo.dart';
import '../logic/word_game_cubit.dart';
import '../logic/word_game_state.dart';
import 'widgets/category_tile.dart';
import 'word_game_screen.dart';
import 'word_game_strings.dart';

class WordCategoriesScreen extends StatelessWidget {
  const WordCategoriesScreen({super.key, required this.onSessionDone});

  final ValueChanged<int> onSessionDone;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<WordGameCubit>(
      create: (_) => WordGameCubit(WordGameRepo())..load(),
      child: _CategoriesView(onSessionDone: onSessionDone),
    );
  }
}

class _CategoriesView extends StatelessWidget {
  const _CategoriesView({required this.onSessionDone});

  final ValueChanged<int> onSessionDone;

  Future<void> _play(BuildContext context, String? categoryKey) async {
    final cubit = context.read<WordGameCubit>();
    if (cubit.state.loading) return;
    cubit.start(categoryKey);
    if (cubit.state.phase != WordGamePhase.playing) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider<WordGameCubit>.value(
          value: cubit,
          child: WordGameScreen(
            onSessionDone: onSessionDone,
            onPlayAgain: () => cubit.start(categoryKey),
          ),
        ),
      ),
    );
    if (!cubit.isClosed) cubit.backToMenu();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = context.strings;

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        backgroundColor: palette.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: IconThemeData(color: palette.text),
        title: Text(
          WordGameStrings.text(strings, 'title'),
          style: TextStyle(
            fontFamily: AppTextStyles.font,
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: palette.text,
          ),
        ),
      ),
      body: SafeArea(
        child: AdaptiveContentWrapper(
          child: BlocBuilder<WordGameCubit, WordGameState>(
            builder: (context, state) {
              final now = DateTime.now();
              return Skeletonizer(
                enabled: state.loading,
                child: CustomScrollView(
                  physics: const BouncingScrollPhysics(),
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                      sliver: SliverToBoxAdapter(
                        child: _ProgressHero(
                          strings: strings,
                          learned: state.learnedCount(),
                          mastered: state.masteredCount(),
                          total: state.words.length,
                          due: state.dueCount(now),
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                      sliver: SliverToBoxAdapter(
                        child: _MixedButton(
                          strings: strings,
                          due: state.dueCount(now),
                          onTap: () => _play(context, null),
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 22, 20, 10),
                      sliver: SliverToBoxAdapter(
                        child: Text(
                          WordGameStrings.text(strings, 'categories'),
                          style: TextStyle(
                            fontFamily: AppTextStyles.font,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: palette.text,
                          ),
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
                      sliver: SliverGrid(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              mainAxisSpacing: 12,
                              crossAxisSpacing: 12,
                              childAspectRatio: 1.05,
                            ),
                        delegate: SliverChildBuilderDelegate((context, index) {
                          final category = WordCategory.all[index];
                          return CategoryTile(
                            category: category,
                            strings: strings,
                            learned: state.learnedIn(category.key),
                            mastered: state.masteredIn(category.key),
                            total: state.loading
                                ? 50
                                : state.totalIn(category.key),
                            onTap: () => _play(context, category.key),
                          );
                        }, childCount: WordCategory.all.length),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ProgressHero extends StatelessWidget {
  const _ProgressHero({
    required this.strings,
    required this.learned,
    required this.mastered,
    required this.total,
    required this.due,
  });

  final AppStrings strings;
  final int learned;
  final int mastered;
  final int total;
  final int due;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final fraction = total == 0 ? 0.0 : learned / total;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: palette.border),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 78,
            height: 78,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox.expand(
                  child: CircularProgressIndicator(
                    value: fraction,
                    strokeWidth: 8,
                    strokeCap: StrokeCap.round,
                    backgroundColor: palette.border,
                    valueColor: const AlwaysStoppedAnimation(AppColors.gold),
                  ),
                ),
                Text(
                  '${(fraction * 100).round()}%',
                  style: TextStyle(
                    fontFamily: AppTextStyles.font,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: palette.text,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _Number(
                  label: WordGameStrings.text(strings, 'learned'),
                  value: '$learned',
                  color: AppColors.goldDeep,
                ),
                _Number(
                  label: WordGameStrings.text(strings, 'mastered'),
                  value: '$mastered',
                  color: AppColors.success,
                ),
                _Number(
                  label: WordGameStrings.text(strings, 'dueToday'),
                  value: '$due',
                  color: AppColors.red,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Number extends StatelessWidget {
  const _Number({required this.label, required this.value, required this.color});

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: TextStyle(
            fontFamily: AppTextStyles.font,
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            fontFamily: AppTextStyles.font,
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: palette.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _MixedButton extends StatelessWidget {
  const _MixedButton({
    required this.strings,
    required this.due,
    required this.onTap,
  });

  final AppStrings strings;
  final int due;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    return Material(
      color: palette.primary,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          child: Row(
            children: [
              const Text('🎲', style: TextStyle(fontSize: 30)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      WordGameStrings.text(strings, 'mixed'),
                      style: TextStyle(
                        fontFamily: AppTextStyles.font,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: palette.onPrimary,
                      ),
                    ),
                    Text(
                      WordGameStrings.text(strings, 'mixedSub'),
                      style: TextStyle(
                        fontFamily: AppTextStyles.font,
                        fontSize: 12.5,
                        color: palette.onPrimary.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.play_circle_fill_rounded, color: AppColors.gold, size: 36),
            ],
          ),
        ),
      ),
    );
  }
}
