import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../../../core/const/app_colors.dart';
import '../../../../core/const/app_text_styles.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/responsive_extension.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/drawn_check.dart';
import '../../data/anki_scheduler.dart';
import '../../data/models/vocab_entry.dart';
import '../../data/repo/german_pronunciation_player.dart';
import '../../logic/vocab_cubit.dart';
import '../vocabulary_strings.dart';

class AnkiReviewSheet extends StatefulWidget {
  const AnkiReviewSheet({
    super.key,
    required this.entries,
    this.practiceAll = false,
  });

  final List<VocabEntry> entries;
  final bool practiceAll;

  @override
  State<AnkiReviewSheet> createState() => _AnkiReviewSheetState();
}

class _AnkiReviewSheetState extends State<AnkiReviewSheet>
    with SingleTickerProviderStateMixin {
  late final List<VocabEntry> _queue;
  late final GermanPronunciationPlayer _player;
  late final AnimationController _flipController;

  int _index = 0;
  int _reviewedCount = 0;
  bool _flipped = false;
  bool _showHint = false;
  bool _germanFirst = true;
  bool _playing = false;
  bool _loadingAudio = false;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final due = widget.entries.where((e) => e.isDueForReview(now)).toList();
    _queue = widget.practiceAll || due.isEmpty ? [...widget.entries] : due;
    _flipController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    );
    _player = GermanPronunciationPlayer(
      fetchAudio: (text) => context.read<VocabCubit>().fetchPronunciation(text),
      onPlayingChanged: (playing) {
        if (mounted) setState(() => _playing = playing);
      },
    );
  }

  @override
  void dispose() {
    _player.dispose();
    _flipController.dispose();
    super.dispose();
  }

  void _flipCard() {
    HapticFeedback.selectionClick();
    if (_flipped) {
      _flipController.reverse();
    } else {
      _flipController.forward();
    }
    setState(() => _flipped = !_flipped);
  }

  Future<void> _pronounce(VocabEntry entry) async {
    final german = entry.germanText;
    if (german == null || german.trim().isEmpty) {
      AppSnackBar.show(
        context,
        VocabularyStrings.text(context.strings, 'translateGermanFirst'),
      );
      return;
    }
    setState(() => _loadingAudio = true);
    try {
      await _player.speak(german);
    } finally {
      if (mounted) setState(() => _loadingAudio = false);
    }
  }

  Future<void> _rate(AnkiRating rating) async {
    HapticFeedback.lightImpact();
    await _player.stop();
    if (!mounted) return;
    final current = _queue[_index];
    final updated = await context.read<VocabCubit>().recordAnkiReview(
      current,
      rating,
    );
    if (!mounted) return;

    _reviewedCount++;

    // Like Anki: pressing "Again" re-queues the card later in this session.
    if (rating == AnkiRating.again && _queue.length > 1) {
      _queue.add(updated);
    } else {
      _queue[_index] = updated;
    }

    if (_index + 1 >= _queue.length) {
      setState(() => _finished = true);
      return;
    }

    _flipController.reset();
    setState(() {
      _index++;
      _flipped = false;
      _showHint = false;
    });
  }

  String _meaningFor(VocabEntry entry, AppStrings strings) {
    if (entry.sourceLanguage != VocabularyLanguage.german) {
      return entry.text;
    }
    return entry.translations[strings.code] ??
        entry.translations['ar'] ??
        entry.translations['en'] ??
        '—';
  }

  String _hintFor(String text) {
    final words = text.trim().split(RegExp(r'\s+'));
    return words
        .map((w) => w.length <= 1 ? w : '${w[0]}${'_' * (w.length - 1)}')
        .join(' ');
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = context.strings;
    String tr(String key) => VocabularyStrings.text(strings, key);

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 24.h),
        child: _queue.isEmpty
            ? _EmptyAnkiView(
                title: tr('ankiAllCaughtUp'),
                buttonLabel: tr('ankiDone'),
                onClose: () => Navigator.of(context).pop(),
              )
            : _finished
            ? _FinishedAnkiView(
                reviewed: _reviewedCount,
                title: tr('ankiSessionDone'),
                subtitle: tr(
                  'ankiSessionDoneSub',
                ).replaceAll('{n}', '$_reviewedCount'),
                buttonLabel: tr('ankiDone'),
                onClose: () => Navigator.of(context).pop(),
              )
            : _buildStudyBody(context, palette, strings, tr),
      ),
    );
  }

  Widget _buildStudyBody(
    BuildContext context,
    AppPalette palette,
    AppStrings strings,
    String Function(String) tr,
  ) {
    final entry = _queue[_index];
    final progress = (_index + 1) / _queue.length;
    final germanText = entry.germanText ?? entry.text;
    final meaningText = _meaningFor(entry, strings);
    final frontText = _germanFirst ? entry.text : meaningText;
    final backText = _germanFirst ? meaningText : germanText;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                tr('ankiTitle'),
                style: AppTextStyles.cardTitle(context),
              ),
            ),
            TextButton.icon(
              onPressed: () {
                setState(() {
                  _germanFirst = !_germanFirst;
                  _flipped = false;
                  _flipController.reset();
                });
              },
              icon: Icon(SolarIconsOutline.refresh, size: 16.r),
              label: Text(
                _germanFirst
                    ? tr('ankiDirectionDeToMeaning')
                    : tr('ankiDirectionMeaningToDe'),
                style: AppTextStyles.caption(
                  context,
                ).copyWith(color: palette.accent, fontWeight: FontWeight.w700),
              ),
            ),
            IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(SolarIconsOutline.closeCircle),
            ),
          ],
        ),
        SizedBox(height: 8.h),
        Row(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 7.h,
                  backgroundColor: palette.surface,
                  color: palette.accent,
                ),
              ),
            ),
            SizedBox(width: 12.w),
            Text(
              '${_index + 1} / ${_queue.length}',
              style: AppTextStyles.caption(
                context,
              ).copyWith(fontWeight: FontWeight.w700),
            ),
          ],
        ),
        SizedBox(height: 18.h),
        GestureDetector(
          onTap: _flipCard,
          child: AnimatedBuilder(
            animation: _flipController,
            builder: (context, child) {
              final angle = _flipController.value * math.pi;
              final isBack = angle > math.pi / 2;
              return Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.0012)
                  ..rotateY(angle),
                child: isBack
                    ? Transform(
                        alignment: Alignment.center,
                        transform: Matrix4.identity()..rotateY(math.pi),
                        child: _AnkiFlashCard(
                          isBack: true,
                          entry: entry,
                          mainText: backText,
                          secondaryText: _germanFirst ? entry.text : meaningText,
                          isGermanMain: !_germanFirst,
                          showHint: false,
                          hintText: '',
                          playing: _playing,
                          loadingAudio: _loadingAudio,
                          onPronounce: () => _pronounce(entry),
                          onToggleHint: null,
                          tr: tr,
                        ),
                      )
                    : _AnkiFlashCard(
                        isBack: false,
                        entry: entry,
                        mainText: frontText,
                        secondaryText: null,
                        isGermanMain:
                            _germanFirst &&
                            entry.sourceLanguage == VocabularyLanguage.german,
                        showHint: _showHint,
                        hintText: _hintFor(backText),
                        playing: _playing,
                        loadingAudio: _loadingAudio,
                        onPronounce: () => _pronounce(entry),
                        onToggleHint: () =>
                            setState(() => _showHint = !_showHint),
                        tr: tr,
                      ),
              );
            },
          ),
        ),
        SizedBox(height: 18.h),
        if (!_flipped)
          SizedBox(
            height: 52.h,
            child: FilledButton.icon(
              onPressed: _flipCard,
              style: FilledButton.styleFrom(
                backgroundColor: palette.primary,
                foregroundColor: palette.onPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16.r),
                ),
              ),
              icon: Icon(SolarIconsOutline.eye, size: 20.r),
              label: Text(tr('ankiShowAnswer')),
            ),
          )
        else
          Row(
            children: [
              _RatingButton(
                label: tr('ankiAgain'),
                interval: AnkiScheduler.formatInterval(
                  AnkiScheduler.schedule(entry, AnkiRating.again).interval,
                  strings.code,
                ),
                color: palette.error,
                onTap: () => _rate(AnkiRating.again),
              ),
              SizedBox(width: 8.w),
              _RatingButton(
                label: tr('ankiHard'),
                interval: AnkiScheduler.formatInterval(
                  AnkiScheduler.schedule(entry, AnkiRating.hard).interval,
                  strings.code,
                ),
                color: AppColors.goldDeep,
                onTap: () => _rate(AnkiRating.hard),
              ),
              SizedBox(width: 8.w),
              _RatingButton(
                label: tr('ankiGood'),
                interval: AnkiScheduler.formatInterval(
                  AnkiScheduler.schedule(entry, AnkiRating.good).interval,
                  strings.code,
                ),
                color: AppColors.info,
                onTap: () => _rate(AnkiRating.good),
              ),
              SizedBox(width: 8.w),
              _RatingButton(
                label: tr('ankiEasy'),
                interval: AnkiScheduler.formatInterval(
                  AnkiScheduler.schedule(entry, AnkiRating.easy).interval,
                  strings.code,
                ),
                color: AppColors.success,
                onTap: () => _rate(AnkiRating.easy),
              ),
            ],
          ),
      ],
    );
  }
}

class _AnkiFlashCard extends StatelessWidget {
  const _AnkiFlashCard({
    required this.isBack,
    required this.entry,
    required this.mainText,
    required this.secondaryText,
    required this.isGermanMain,
    required this.showHint,
    required this.hintText,
    required this.playing,
    required this.loadingAudio,
    required this.onPronounce,
    required this.onToggleHint,
    required this.tr,
  });

  final bool isBack;
  final VocabEntry entry;
  final String mainText;
  final String? secondaryText;
  final bool isGermanMain;
  final bool showHint;
  final String hintText;
  final bool playing;
  final bool loadingAudio;
  final VoidCallback onPronounce;
  final VoidCallback? onToggleHint;
  final String Function(String) tr;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    return Container(
      constraints: BoxConstraints(minHeight: 235.h),
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        color: isBack ? palette.surface : palette.card,
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(
          color: isBack
              ? palette.accent.withValues(alpha: .45)
              : palette.border,
          width: isBack ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .06),
            blurRadius: 20.r,
            offset: Offset(0, 8.h),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: palette.accent.withValues(alpha: .12),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Text(
                  entry.level,
                  style: AppTextStyles.caption(context).copyWith(
                    color: palette.accent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              if (entry.correctStreak > 0)
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: AppColors.gold.withValues(alpha: .18),
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Text(
                    '🔥 ${entry.correctStreak}',
                    style: AppTextStyles.caption(
                      context,
                    ).copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
              const Spacer(),
              ActionChip(
                onPressed: loadingAudio ? null : onPronounce,
                avatar: loadingAudio
                    ? SizedBox(
                        width: 14.r,
                        height: 14.r,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: palette.accent,
                        ),
                      )
                    : Icon(
                        playing
                            ? SolarIconsBold.volumeLoud
                            : SolarIconsOutline.volumeLoud,
                        size: 16.r,
                        color: palette.accent,
                      ),
                label: Text(tr('listen')),
                side: BorderSide(color: palette.border),
              ),
            ],
          ),
          SizedBox(height: 18.h),
          if (secondaryText != null) ...[
            Text(
              secondaryText!,
              textAlign: TextAlign.center,
              style: AppTextStyles.caption(
                context,
              ).copyWith(fontSize: 14.sp, color: palette.textSecondary),
            ),
            SizedBox(height: 8.h),
          ],
          Directionality(
            textDirection: isGermanMain ? TextDirection.ltr : TextDirection.rtl,
            child: Text(
              mainText,
              textAlign: TextAlign.center,
              style: AppTextStyles.appName(
                context,
              ).copyWith(fontSize: 26.sp, height: 1.35),
            ),
          ),
          SizedBox(height: 18.h),
          if (!isBack && onToggleHint != null)
            Column(
              children: [
                if (showHint)
                  Padding(
                    padding: EdgeInsets.only(bottom: 8.h),
                    child: Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(
                        hintText,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.caption(context).copyWith(
                          color: palette.accent,
                          letterSpacing: 1.4,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TextButton.icon(
                      onPressed: onToggleHint,
                      icon: Icon(SolarIconsOutline.lightbulb, size: 16.r),
                      label: Text(tr('ankiHint')),
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      tr('ankiTapToFlip'),
                      style: AppTextStyles.caption(
                        context,
                      ).copyWith(color: palette.hint),
                    ),
                  ],
                ),
              ],
            )
          else
            Text(
              tr('ankiTapToFlip'),
              style: AppTextStyles.caption(
                context,
              ).copyWith(color: palette.hint),
            ),
        ],
      ),
    );
  }
}

class _RatingButton extends StatelessWidget {
  const _RatingButton({
    required this.label,
    required this.interval,
    required this.color,
    required this.onTap,
  });

  final String label;
  final String interval;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: color.withValues(alpha: .13),
        borderRadius: BorderRadius.circular(14.r),
        child: InkWell(
          borderRadius: BorderRadius.circular(14.r),
          onTap: onTap,
          child: Container(
            padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 4.w),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(color: color.withValues(alpha: .45)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption(context).copyWith(
                    color: color,
                    fontWeight: FontWeight.w700,
                    fontSize: 12.sp,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  interval,
                  style: AppTextStyles.caption(context).copyWith(
                    color: color.withValues(alpha: .9),
                    fontSize: 10.sp,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyAnkiView extends StatelessWidget {
  const _EmptyAnkiView({
    required this.title,
    required this.buttonLabel,
    required this.onClose,
  });

  final String title;
  final String buttonLabel;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(height: 12.h),
        DrawnCheck(size: 72.r, color: AppColors.success),
        SizedBox(height: 16.h),
        Text(
          title,
          textAlign: TextAlign.center,
          style: AppTextStyles.cardTitle(context),
        ),
        SizedBox(height: 20.h),
        SizedBox(
          width: double.infinity,
          height: 48.h,
          child: FilledButton(onPressed: onClose, child: Text(buttonLabel)),
        ),
      ],
    );
  }
}

class _FinishedAnkiView extends StatelessWidget {
  const _FinishedAnkiView({
    required this.reviewed,
    required this.title,
    required this.subtitle,
    required this.buttonLabel,
    required this.onClose,
  });

  final int reviewed;
  final String title;
  final String subtitle;
  final String buttonLabel;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(height: 10.h),
        DrawnCheck(size: 84.r, color: AppColors.success),
        SizedBox(height: 16.h),
        Text(
          title,
          textAlign: TextAlign.center,
          style: AppTextStyles.cardTitle(context),
        ),
        SizedBox(height: 6.h),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: AppTextStyles.caption(
            context,
          ).copyWith(color: palette.textSecondary),
        ),
        SizedBox(height: 22.h),
        SizedBox(
          width: double.infinity,
          height: 50.h,
          child: FilledButton(
            onPressed: onClose,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.success,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15.r),
              ),
            ),
            child: Text(buttonLabel),
          ),
        ),
      ],
    );
  }
}
