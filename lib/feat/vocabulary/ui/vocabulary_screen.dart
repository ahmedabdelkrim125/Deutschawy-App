import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../../core/const/app_colors.dart';
import '../../../core/const/app_text_styles.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/localization/main_strings.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/utils/responsive_extension.dart';
import '../../../core/widgets/app_skeleton.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../home/logic/home_cubit.dart';
import '../../wordgame/ui/widgets/word_game_banner.dart';
import '../../wordgame/ui/word_categories_screen.dart';
import '../data/models/vocab_entry.dart';
import '../data/repo/german_pronunciation_player.dart';
import '../logic/vocab_cubit.dart';
import '../logic/vocab_state.dart';
import 'vocab_entry_sheet.dart';
import 'vocabulary_strings.dart';
import 'widgets/anki_review_sheet.dart';
import 'widgets/reminder_picker_sheet.dart';
import 'widgets/vocab_quiz_sheet.dart';

class VocabularyScreen extends StatelessWidget {
  const VocabularyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _VocabularyView();
  }
}

class _VocabularyView extends StatefulWidget {
  const _VocabularyView();

  @override
  State<_VocabularyView> createState() => _VocabularyViewState();
}

class _VocabularyViewState extends State<_VocabularyView>
    with WidgetsBindingObserver {
  final _searchController = TextEditingController();
  VocabularyKind? _kind;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      unawaited(context.read<VocabCubit>().load(context.strings.code));
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _addEntry() async {
    final cubit = context.read<VocabCubit>();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: context.colors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
      ),
      builder: (_) =>
          BlocProvider.value(value: cubit, child: const VocabEntrySheet()),
    );
  }

  Future<void> _openAnkiReview(List<VocabEntry> entries) async {
    final cubit = context.read<VocabCubit>();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: context.colors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
      ),
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: AnkiReviewSheet(entries: entries),
      ),
    );
  }

  Future<void> _openQuiz(
    List<VocabEntry> entries, {
    VocabEntry? singleEntry,
  }) async {
    final cubit = context.read<VocabCubit>();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: context.colors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
      ),
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: VocabQuizSheet(entries: entries, singleEntry: singleEntry),
      ),
    );
  }

  Future<void> _editReminder(VocabEntry entry) async {
    final cubit = context.read<VocabCubit>();
    final updated = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: context.colors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
      ),
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: ReminderEditSheet(entry: entry),
      ),
    );
    if (updated == true && mounted) {
      _showMessage(
        context,
        VocabularyStrings.text(context.strings, 'reminderUpdated'),
      );
    }
  }

  void _openWordGame() {
    final home = context.read<HomeCubit>();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => WordCategoriesScreen(
          onSessionDone: (minutes) => home.addStudyMinutes(minutes),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = context.strings;
    String tr(String key) => VocabularyStrings.text(strings, key);

    return Scaffold(
      backgroundColor: palette.background,
      body: SafeArea(
        bottom: false,
        child: AdaptiveContentWrapper(
          child: BlocConsumer<VocabCubit, VocabState>(
            listenWhen: (previous, current) =>
                previous.error != current.error ||
                previous.reminderPermissionDenied !=
                    current.reminderPermissionDenied,
            listener: (context, state) {
              if (state.reminderPermissionDenied) {
                _showMessage(context, tr('permission'));
              } else if (state.error != null) {
                _showMessage(
                  context,
                  state.error!.startsWith('notification_schedule_error')
                      ? tr('reminderError')
                      : tr('saveError'),
                );
              }
            },
            builder: (context, state) {
              final query = _searchController.text.trim().toLowerCase();
              final entries = state.visibleEntries.where((entry) {
                final matchesKind = _kind == null || entry.kind == _kind;
                return matchesKind && entry.text.toLowerCase().contains(query);
              }).toList();

              return CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 0),
                    sliver: SliverToBoxAdapter(
                      child: _Header(onAdd: _addEntry),
                    ),
                  ),
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 0),
                    sliver: SliverToBoxAdapter(
                      child: WordGameBanner(onTap: _openWordGame),
                    ),
                  ),
                  if (!state.loading && state.entries.isNotEmpty)
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 0),
                      sliver: SliverToBoxAdapter(
                        child: _StudyHubCard(
                          state: state,
                          onStartAnki: () => _openAnkiReview(
                            entries.isNotEmpty ? entries : state.entries,
                          ),
                          onStartQuiz: () => _openQuiz(
                            entries.isNotEmpty ? entries : state.entries,
                          ),
                        ),
                      ),
                    ),
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 0),
                    sliver: SliverToBoxAdapter(
                      child: TextField(
                        controller: _searchController,
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          hintText: tr('search'),
                          prefixIcon: const Icon(SolarIconsOutline.magnifier),
                          filled: true,
                          fillColor: palette.card,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16.r),
                            borderSide: BorderSide(color: palette.border),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16.r),
                            borderSide: BorderSide(color: palette.border),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16.r),
                            borderSide: BorderSide(color: palette.accent),
                          ),
                        ),
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(20.w, 14.h, 20.w, 0),
                    sliver: SliverToBoxAdapter(
                      child: _KindFilters(
                        selected: _kind,
                        onSelected: (kind) => setState(() => _kind = kind),
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 0),
                    sliver: SliverToBoxAdapter(
                      child: _LevelFilters(
                        selected: state.selectedLevel,
                        onSelected: context.read<VocabCubit>().selectLevel,
                      ),
                    ),
                  ),
                  if (state.loading)
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(20.w, 18.h, 20.w, 0),
                      sliver: SliverToBoxAdapter(
                        child: Skeletonizer(
                          effect: SolidColorEffect(color: palette.border),
                          child: Column(
                            children: [
                              for (var index = 0; index < 3; index++)
                                const _VocabSkeletonCard(),
                            ],
                          ),
                        ),
                      ),
                    )
                  else if (entries.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: _EmptyState(
                        title: tr('empty'),
                        subtitle: tr('emptyHint'),
                        onAdd: _addEntry,
                      ),
                    )
                  else
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 130.h),
                      sliver: SliverList.separated(
                        itemCount: entries.length,
                        separatorBuilder: (_, _) => SizedBox(height: 12.h),
                        itemBuilder: (context, index) {
                          final entry = entries[index];
                          return TweenAnimationBuilder<double>(
                            key: ValueKey(entry.id),
                            tween: Tween(begin: 0, end: 1),
                            duration: Duration(
                              milliseconds:
                                  240 + index.clamp(0, 6).toInt() * 35,
                            ),
                            curve: Curves.easeOutCubic,
                            builder: (context, value, child) => Opacity(
                              opacity: value,
                              child: Transform.translate(
                                offset: Offset(0, (1 - value) * 12.h),
                                child: child,
                              ),
                            ),
                            child: _VocabEntryCard(
                              entry: entry,
                              busy: state.busyEntryId == entry.id,
                              onEditReminder: () => _editReminder(entry),
                              onTest: () => _openQuiz(
                                state.entries,
                                singleEntry: entry,
                              ),
                              onDelete: () => _confirmDelete(context, entry),
                            ),
                          );
                        },
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, VocabEntry entry) async {
    final strings = context.strings;
    String tr(String key) => VocabularyStrings.text(strings, key);
    final confirmed = await showGeneralDialog<bool>(
      context: context,
      barrierDismissible: true,
      barrierLabel: tr('cancel'),
      barrierColor: Colors.black.withValues(alpha: .42),
      transitionDuration: const Duration(milliseconds: 260),
      pageBuilder: (dialogContext, animation, secondaryAnimation) {
        final palette = dialogContext.colors;
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Container(
            padding: EdgeInsets.all(22.r),
            decoration: BoxDecoration(
              color: palette.card,
              borderRadius: BorderRadius.circular(28.r),
              border: Border.all(color: palette.border),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: .12),
                  blurRadius: 28.r,
                  offset: Offset(0, 12.h),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  width: 58.r,
                  height: 58.r,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: palette.error.withValues(alpha: .10),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    SolarIconsBold.trashBinTrash,
                    color: palette.error,
                    size: 26.r,
                  ),
                ),
                SizedBox(height: 16.h),
                Text(
                  tr('deleteTitle'),
                  style: AppTextStyles.cardTitle(dialogContext),
                ),
                SizedBox(height: 6.h),
                Text(
                  tr('deleteDescription'),
                  style: AppTextStyles.caption(
                    dialogContext,
                  ).copyWith(color: palette.textSecondary),
                ),
                SizedBox(height: 16.h),
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(
                    horizontal: 14.w,
                    vertical: 12.h,
                  ),
                  decoration: BoxDecoration(
                    color: palette.surface,
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: Directionality(
                    textDirection:
                        entry.sourceLanguage == VocabularyLanguage.arabic
                        ? TextDirection.rtl
                        : TextDirection.ltr,
                    child: Text(
                      entry.text,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.fieldLabel(dialogContext),
                    ),
                  ),
                ),
                SizedBox(height: 20.h),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () => Navigator.pop(dialogContext, true),
                        icon: Icon(SolarIconsBold.trashBinTrash, size: 18.r),
                        label: Text(tr('delete')),
                        style: FilledButton.styleFrom(
                          backgroundColor: palette.error,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(vertical: 13.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15.r),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(dialogContext, false),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: palette.text,
                          side: BorderSide(color: palette.border),
                          padding: EdgeInsets.symmetric(vertical: 13.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15.r),
                          ),
                        ),
                        child: Text(tr('cancel')),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final curve = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(begin: .92, end: 1).animate(curve),
            child: child,
          ),
        );
      },
    );
    if (confirmed == true && context.mounted) {
      await context.read<VocabCubit>().remove(entry);
    }
  }

  void _showMessage(BuildContext context, String message) {
    AppSnackBar.show(context, message);
  }
}

class _StudyHubCard extends StatelessWidget {
  const _StudyHubCard({
    required this.state,
    required this.onStartAnki,
    required this.onStartQuiz,
  });

  final VocabState state;
  final VoidCallback onStartAnki;
  final VoidCallback onStartQuiz;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = context.strings;
    String tr(String key) => VocabularyStrings.text(strings, key);

    final dueCount = state.dueEntries().length;
    final newCount = state.countByMastery(VocabMastery.newCard);
    final learningCount =
        state.countByMastery(VocabMastery.learning) +
        state.countByMastery(VocabMastery.reviewing);
    final masteredCount = state.countByMastery(VocabMastery.mastered);

    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            palette.accent.withValues(alpha: .10),
            palette.gold.withValues(alpha: .07),
          ],
        ),
        borderRadius: BorderRadius.circular(22.r),
        border: Border.all(color: palette.accent.withValues(alpha: .24)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _StatBadge(
                label: tr('ankiDueNow'),
                count: dueCount,
                color: palette.accent,
              ),
              SizedBox(width: 8.w),
              _StatBadge(
                label: tr('ankiNew'),
                count: newCount,
                color: AppColors.info,
              ),
              SizedBox(width: 8.w),
              _StatBadge(
                label: tr('ankiLearning'),
                count: learningCount,
                color: AppColors.goldDeep,
              ),
              SizedBox(width: 8.w),
              _StatBadge(
                label: tr('ankiMastered'),
                count: masteredCount,
                color: AppColors.success,
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: onStartAnki,
                  style: FilledButton.styleFrom(
                    backgroundColor: palette.accent,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 12.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14.r),
                    ),
                  ),
                  icon: Icon(SolarIconsBold.layersMinimalistic, size: 18.r),
                  label: Text(
                    dueCount > 0
                        ? '${tr('ankiStart')} ($dueCount)'
                        : tr('ankiStart'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: FilledButton.icon(
                  onPressed: onStartQuiz,
                  style: FilledButton.styleFrom(
                    backgroundColor: palette.primary,
                    foregroundColor: palette.onPrimary,
                    padding: EdgeInsets.symmetric(vertical: 12.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14.r),
                    ),
                  ),
                  icon: Icon(SolarIconsBold.star, size: 18.r),
                  label: Text(
                    tr('testMe'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatBadge extends StatelessWidget {
  const _StatBadge({
    required this.label,
    required this.count,
    required this.color,
  });

  final String label;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 4.w),
        decoration: BoxDecoration(
          color: palette.card.withValues(alpha: .88),
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: palette.border),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$count',
              style: AppTextStyles.fieldLabel(
                context,
              ).copyWith(color: color, fontSize: 15.sp),
            ),
            SizedBox(height: 1.h),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.caption(context).copyWith(fontSize: 10.sp),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = context.strings;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                VocabularyStrings.text(strings, 'title'),
                style: AppTextStyles.cardTitle(context),
              ),
              SizedBox(height: 5.h),
              Text(
                VocabularyStrings.text(strings, 'subtitle'),
                style: AppTextStyles.caption(context),
              ),
            ],
          ),
        ),
        SizedBox(width: 12.w),
        IconButton.filled(
          onPressed: onAdd,
          tooltip: VocabularyStrings.text(strings, 'add'),
          style: IconButton.styleFrom(
            backgroundColor: palette.accent,
            foregroundColor: Colors.white,
          ),
          icon: const Icon(SolarIconsBold.addCircle),
        ),
      ],
    );
  }
}

class _KindFilters extends StatelessWidget {
  const _KindFilters({required this.selected, required this.onSelected});

  final VocabularyKind? selected;
  final ValueChanged<VocabularyKind?> onSelected;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    String tr(String key) => VocabularyStrings.text(strings, key);
    return Wrap(
      spacing: 8.w,
      children: [
        _FilterChip(
          label: tr('all'),
          selected: selected == null,
          onTap: () => onSelected(null),
        ),
        _FilterChip(
          label: tr('word'),
          selected: selected == VocabularyKind.word,
          onTap: () => onSelected(VocabularyKind.word),
        ),
        _FilterChip(
          label: tr('dailyCollection'),
          selected: selected == VocabularyKind.dailyPhrase,
          onTap: () => onSelected(VocabularyKind.dailyPhrase),
        ),
      ],
    );
  }
}

class _LevelFilters extends StatelessWidget {
  const _LevelFilters({required this.selected, required this.onSelected});

  final String selected;
  final ValueChanged<String> onSelected;

  static const _levels = ['All', 'A1', 'A2', 'B1', 'B2', 'C1'];

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final level in _levels) ...[
            _FilterChip(
              label: level == 'All'
                  ? VocabularyStrings.text(strings, 'allLevels')
                  : level,
              selected: selected == level,
              onTap: () => onSelected(level),
            ),
            SizedBox(width: 7.w),
          ],
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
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
      selectedColor: palette.accent.withValues(alpha: .13),
      backgroundColor: palette.card,
      side: BorderSide(color: selected ? palette.accent : palette.border),
      labelStyle: AppTextStyles.caption(context).copyWith(
        color: selected ? palette.accent : palette.text,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
      ),
      showCheckmark: false,
    );
  }
}

class _VocabEntryCard extends StatefulWidget {
  const _VocabEntryCard({
    required this.entry,
    required this.busy,
    required this.onEditReminder,
    required this.onTest,
    required this.onDelete,
  });

  final VocabEntry entry;
  final bool busy;
  final VoidCallback onEditReminder;
  final VoidCallback onTest;
  final VoidCallback onDelete;

  @override
  State<_VocabEntryCard> createState() => _VocabEntryCardState();
}

class _VocabEntryCardState extends State<_VocabEntryCard> {
  late final GermanPronunciationPlayer _player;
  bool _playing = false;
  bool _loadingAudio = false;
  double _rate = 1;

  @override
  void initState() {
    super.initState();
    _player = GermanPronunciationPlayer(
      fetchAudio: (text) => context.read<VocabCubit>().fetchPronunciation(text),
      onPlayingChanged: (playing) {
        if (mounted) setState(() => _playing = playing);
      },
    );
  }

  @override
  void didUpdateWidget(covariant _VocabEntryCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.entry.id != widget.entry.id) _player.stop();
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _play() async {
    setState(() => _loadingAudio = true);
    try {
      final germanText = widget.entry.germanText;
      if (germanText == null || germanText.trim().isEmpty) {
        _message(
          VocabularyStrings.text(context.strings, 'translateGermanFirst'),
        );
        return;
      }
      await _player.speak(germanText, rate: _rate);
    } catch (error) {
      debugPrint('Pronunciation playback failed: $error');
      if (mounted) {
        _message(VocabularyStrings.text(context.strings, 'audioPlaybackError'));
      }
    } finally {
      if (mounted) setState(() => _loadingAudio = false);
    }
  }

  Future<void> _translate(VocabularyLanguage language) async {
    try {
      await context.read<VocabCubit>().translate(widget.entry, language);
    } catch (_) {
      if (mounted) {
        _message(VocabularyStrings.text(context.strings, 'translationMissing'));
      }
    }
  }

  void _message(String text) {
    AppSnackBar.show(context, text);
  }

  String _languageLabel(VocabularyLanguage language) => switch (language) {
    VocabularyLanguage.arabic => 'العربية',
    VocabularyLanguage.german => 'Deutsch',
    VocabularyLanguage.english => 'English',
  };

  (String, Color) _masteryBadge(
    VocabMastery mastery,
    String Function(String) tr,
    AppPalette palette,
  ) => switch (mastery) {
    VocabMastery.newCard => (tr('ankiNew'), AppColors.info),
    VocabMastery.learning => (tr('ankiLearning'), AppColors.goldDeep),
    VocabMastery.reviewing => (tr('ankiReviewing'), palette.accent),
    VocabMastery.mastered => (tr('ankiMastered'), AppColors.success),
  };

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = context.strings;
    String tr(String key) => VocabularyStrings.text(strings, key);
    final masteryInfo = _masteryBadge(widget.entry.mastery, tr, palette);
    final reminderMinutes = widget.entry.reminderEveryMinutes;

    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: palette.border),
        boxShadow: [
          BoxShadow(
            color: palette.text.withValues(alpha: .035),
            blurRadius: 14.r,
            offset: Offset(0, 4.h),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Wrap(
                  spacing: 6.w,
                  runSpacing: 6.h,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 9.w,
                        vertical: 5.h,
                      ),
                      decoration: BoxDecoration(
                        color: palette.accent.withValues(alpha: .10),
                        borderRadius: BorderRadius.circular(9.r),
                      ),
                      child: Text(
                        widget.entry.level,
                        style: AppTextStyles.caption(context).copyWith(
                          color: palette.accent,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 8.w,
                        vertical: 4.h,
                      ),
                      decoration: BoxDecoration(
                        color: masteryInfo.$2.withValues(alpha: .12),
                        borderRadius: BorderRadius.circular(9.r),
                      ),
                      child: Text(
                        masteryInfo.$1,
                        style: AppTextStyles.caption(context).copyWith(
                          color: masteryInfo.$2,
                          fontWeight: FontWeight.w700,
                          fontSize: 10.sp,
                        ),
                      ),
                    ),
                    Text(
                      widget.entry.kind == VocabularyKind.word
                          ? tr('word')
                          : tr('phrase'),
                      style: AppTextStyles.caption(context),
                    ),
                    InkWell(
                      onTap: widget.onEditReminder,
                      borderRadius: BorderRadius.circular(10.r),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 7.w,
                          vertical: 4.h,
                        ),
                        decoration: BoxDecoration(
                          color: reminderMinutes > 0
                              ? palette.accent.withValues(alpha: .08)
                              : palette.surface,
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              reminderMinutes > 0
                                  ? SolarIconsBold.bell
                                  : SolarIconsOutline.bell,
                              size: 14.r,
                              color: reminderMinutes > 0
                                  ? palette.accent
                                  : palette.textSecondary,
                            ),
                            SizedBox(width: 4.w),
                            Text(
                              reminderMinutes > 0
                                  ? strings.notificationIntervalMinutes(
                                      reminderMinutes,
                                    )
                                  : tr('addReminder'),
                              style: AppTextStyles.caption(context).copyWith(
                                fontSize: 10.sp,
                                color: reminderMinutes > 0
                                    ? palette.accent
                                    : palette.textSecondary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: widget.onDelete,
                tooltip: tr('delete'),
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  SolarIconsOutline.trashBinTrash,
                  color: palette.hint,
                  size: 20.r,
                ),
              ),
            ],
          ),
          Directionality(
            textDirection:
                widget.entry.sourceLanguage == VocabularyLanguage.arabic
                ? TextDirection.rtl
                : TextDirection.ltr,
            child: Text(
              widget.entry.text,
              style: AppTextStyles.fieldLabel(
                context,
              ).copyWith(fontSize: 20.sp, height: 1.4),
            ),
          ),
          if (widget.entry.translations.isNotEmpty) ...[
            SizedBox(height: 6.h),
            for (final translation in widget.entry.translations.entries)
              Padding(
                padding: EdgeInsets.only(bottom: 3.h),
                child: Directionality(
                  textDirection:
                      translation.key == VocabularyLanguage.arabic.code
                      ? TextDirection.rtl
                      : TextDirection.ltr,
                  child: Text(
                    '${_languageLabel(VocabularyLanguage.fromCode(translation.key))}: ${translation.value}',
                    style: AppTextStyles.caption(
                      context,
                    ).copyWith(color: palette.textSecondary),
                  ),
                ),
              ),
          ],
          SizedBox(height: 12.h),
          Wrap(
            spacing: 7.w,
            runSpacing: 4.h,
            children: [
              for (final language in VocabularyLanguage.values)
                if (language != widget.entry.sourceLanguage)
                  ActionChip(
                    onPressed: widget.busy ? null : () => _translate(language),
                    avatar: widget.busy
                        ? SkeletonPill(
                            width: 14,
                            height: 12,
                            color: palette.accent.withValues(alpha: 0.35),
                          )
                        : Icon(SolarIconsOutline.translation, size: 16.r),
                    label: Text(_languageLabel(language)),
                    side: BorderSide(color: palette.border),
                  ),
              ActionChip(
                onPressed: _loadingAudio
                    ? null
                    : _playing
                    ? _player.pause
                    : _play,
                avatar: _loadingAudio
                    ? SkeletonPill(
                        width: 14,
                        height: 12,
                        color: palette.accent.withValues(alpha: 0.35),
                      )
                    : Icon(
                        _playing
                            ? SolarIconsBold.pause
                            : SolarIconsOutline.volumeLoud,
                        size: 17.r,
                      ),
                label: Text(tr('listen')),
                side: BorderSide(color: palette.border),
              ),
              PopupMenuButton<double>(
                tooltip: tr('listen'),
                initialValue: _rate,
                onSelected: (rate) async {
                  setState(() => _rate = rate);
                  await _player.setRate(rate);
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: .75, child: Text('0.75x')),
                  PopupMenuItem(value: 1, child: Text('1x')),
                  PopupMenuItem(value: 1.25, child: Text('1.25x')),
                  PopupMenuItem(value: 1.5, child: Text('1.5x')),
                ],
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 11.w,
                    vertical: 8.h,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: palette.border),
                    borderRadius: BorderRadius.circular(18.r),
                  ),
                  child: Text(
                    '${_rate}x',
                    style: AppTextStyles.caption(context),
                  ),
                ),
              ),
              ActionChip(
                onPressed: widget.onTest,
                avatar: Icon(
                  SolarIconsOutline.star,
                  size: 16.r,
                  color: palette.accent,
                ),
                label: Text(
                  tr('testThisWord'),
                  style: AppTextStyles.caption(context).copyWith(
                    color: palette.accent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                backgroundColor: palette.accent.withValues(alpha: .08),
                side: BorderSide(color: palette.accent.withValues(alpha: .35)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _VocabSkeletonCard extends StatelessWidget {
  const _VocabSkeletonCard();

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    return Container(
      height: 150.h,
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('A1    Daily phrase'),
          SizedBox(height: 16.h),
          const Text('Ein schöner Beispielsatz wird hier angezeigt'),
          const Spacer(),
          const Text('Translate    Play    1x'),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.title,
    required this.subtitle,
    required this.onAdd,
  });

  final String title;
  final String subtitle;
  final VoidCallback onAdd;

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
            Icon(
              SolarIconsOutline.bookBookmark,
              size: 46.r,
              color: palette.accent,
            ),
            SizedBox(height: 14.h),
            Text(title, style: AppTextStyles.cardTitle(context)),
            SizedBox(height: 7.h),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: AppTextStyles.caption(context),
            ),
            SizedBox(height: 18.h),
            FilledButton(
              onPressed: onAdd,
              child: Text(VocabularyStrings.text(strings, 'add')),
            ),
          ],
        ),
      ),
    );
  }
}
