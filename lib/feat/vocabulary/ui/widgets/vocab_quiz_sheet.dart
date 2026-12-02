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
import '../../data/vocab_answer_checker.dart';
import '../../logic/vocab_cubit.dart';
import '../vocabulary_strings.dart';

enum VocabQuizMode { write, listen, scramble, choice }

class VocabQuizSheet extends StatefulWidget {
  const VocabQuizSheet({
    super.key,
    required this.entries,
    this.singleEntry,
  });

  final List<VocabEntry> entries;
  final VocabEntry? singleEntry;

  @override
  State<VocabQuizSheet> createState() => _VocabQuizSheetState();
}

class _VocabQuizSheetState extends State<VocabQuizSheet> {
  static const List<String> _umlautKeys = ['ä', 'ö', 'ü', 'ß', 'Ä', 'Ö', 'Ü'];

  late final List<VocabEntry> _items;
  late final GermanPronunciationPlayer _player;
  final TextEditingController _controller = TextEditingController();
  final FocusNode _inputFocus = FocusNode();

  VocabQuizMode _mode = VocabQuizMode.write;
  int _index = 0;
  int _correctCount = 0;
  int _revealedHintChars = 0;
  VocabCheckResult? _result;
  bool _finished = false;
  bool _playing = false;
  bool _loadingAudio = false;

  // Scramble tiles state
  List<String> _scramblePool = const [];
  List<int> _pickedTileIndices = const [];

  // Multiple choice state
  List<VocabEntry> _choiceOptions = const [];
  int? _pickedChoice;

  @override
  void initState() {
    super.initState();
    if (widget.singleEntry != null) {
      _items = [widget.singleEntry!];
    } else {
      final list = [...widget.entries]..shuffle(math.Random());
      _items = list.take(10).toList();
    }
    _player = GermanPronunciationPlayer(
      fetchAudio: (text) => context.read<VocabCubit>().fetchPronunciation(text),
      onPlayingChanged: (playing) {
        if (mounted) setState(() => _playing = playing);
      },
    );
    _prepareCurrentQuestion();
  }

  @override
  void dispose() {
    _player.dispose();
    _controller.dispose();
    _inputFocus.dispose();
    super.dispose();
  }

  VocabEntry get _current => _items[_index];

  String _targetGerman(VocabEntry entry) => entry.germanText ?? entry.text;

  String _promptMeaning(VocabEntry entry, AppStrings strings) {
    if (entry.sourceLanguage != VocabularyLanguage.german) {
      return entry.text;
    }
    return entry.translations[strings.code] ??
        entry.translations['ar'] ??
        entry.translations['en'] ??
        '';
  }

  void _prepareCurrentQuestion() {
    _controller.clear();
    _result = null;
    _revealedHintChars = 0;
    _pickedChoice = null;

    if (_items.isEmpty) return;
    final target = _targetGerman(_current).trim();
    final words = target.split(RegExp(r'\s+'));
    final tokens = words.length > 1 ? words : target.split('');
    final shuffled = [...tokens]..shuffle(math.Random());
    // Ensure scrambled order differs when possible
    if (tokens.length > 1 && shuffled.join() == tokens.join()) {
      shuffled.insert(0, shuffled.removeLast());
    }
    _scramblePool = shuffled;
    _pickedTileIndices = [];

    // Multiple choice options
    final pool = [...widget.entries]..removeWhere((e) => e.id == _current.id);
    pool.shuffle(math.Random());
    _choiceOptions = [_current, ...pool.take(3)]..shuffle(math.Random());

    if (_mode == VocabQuizMode.listen) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _speakCurrent();
      });
    }
  }

  Future<void> _speakCurrent({double rate = 1.0}) async {
    final german = _current.germanText;
    if (german == null || german.trim().isEmpty) {
      AppSnackBar.show(
        context,
        VocabularyStrings.text(context.strings, 'translateGermanFirst'),
      );
      return;
    }
    setState(() => _loadingAudio = true);
    try {
      await _player.speak(german, rate: rate);
    } finally {
      if (mounted) setState(() => _loadingAudio = false);
    }
  }

  void _insertCharacter(String char) {
    final text = _controller.text;
    final selection = _controller.selection;
    final start = selection.isValid ? selection.start : text.length;
    final end = selection.isValid ? selection.end : text.length;
    final nextText = text.replaceRange(start, end, char);
    _controller.value = TextEditingValue(
      text: nextText,
      selection: TextSelection.collapsed(offset: start + char.length),
    );
    _inputFocus.requestFocus();
  }

  void _revealHint() {
    final target = _targetGerman(_current);
    setState(() {
      _revealedHintChars = (_revealedHintChars + 1).clamp(1, target.length);
    });
  }

  Future<void> _submitTextAnswer(String answer) async {
    final target = _targetGerman(_current);
    final result = VocabAnswerChecker.check(
      expected: target,
      userInput: answer,
    );
    if (result.isCorrect) {
      HapticFeedback.mediumImpact();
      _correctCount++;
      await context.read<VocabCubit>().recordAnkiReview(
        _current,
        _revealedHintChars == 0 ? AnkiRating.good : AnkiRating.hard,
      );
      if (mounted) {
        _speakAfterResult();
      }
    } else {
      HapticFeedback.heavyImpact();
      await context.read<VocabCubit>().recordAnkiReview(
        _current,
        AnkiRating.again,
      );
    }
    if (mounted) setState(() => _result = result);
  }

  void _speakAfterResult() {
    final german = _current.germanText;
    if (german != null && german.isNotEmpty) {
      _speakCurrent();
    }
  }

  Future<void> _pickChoiceOption(int index) async {
    if (_result != null) return;
    final chosen = _choiceOptions[index];
    final isRight = chosen.id == _current.id;
    setState(() => _pickedChoice = index);

    final target = _targetGerman(_current);
    final chosenLabel = _targetGerman(chosen);
    final result = VocabCheckResult(
      isCorrect: isRight,
      expected: target,
      actual: chosenLabel,
      expectedDiff: [
        for (final c in target.split('')) DiffChar(c, DiffKind.equal),
      ],
      actualDiff: [
        for (final c in chosenLabel.split(''))
          DiffChar(c, isRight ? DiffKind.equal : DiffKind.wrong),
      ],
      mistakes: isRight
          ? const []
          : [
              MistakeDetail(
                type: MistakeIssueType.spelling,
                actual: chosenLabel,
                expected: target,
              ),
            ],
      similarity: isRight ? 1.0 : 0.0,
    );

    if (isRight) {
      HapticFeedback.mediumImpact();
      _correctCount++;
      await context.read<VocabCubit>().recordAnkiReview(
        _current,
        AnkiRating.good,
      );
      if (mounted) _speakAfterResult();
    } else {
      HapticFeedback.heavyImpact();
      await context.read<VocabCubit>().recordAnkiReview(
        _current,
        AnkiRating.again,
      );
    }
    if (mounted) setState(() => _result = result);
  }

  void _retryCurrent() {
    setState(() {
      _result = null;
      _pickedChoice = null;
      _pickedTileIndices = [];
      _controller.clear();
    });
  }

  void _nextQuestion() {
    _player.stop();
    if (_index + 1 >= _items.length) {
      setState(() => _finished = true);
      return;
    }
    setState(() {
      _index++;
      _prepareCurrentQuestion();
    });
  }

  void _switchMode(VocabQuizMode mode) {
    if (_mode == mode) return;
    _player.stop();
    setState(() {
      _mode = mode;
      _prepareCurrentQuestion();
    });
  }

  String _assembledScramble() {
    final isPhrase = _targetGerman(_current).trim().contains(' ');
    final joined = _pickedTileIndices.map((i) => _scramblePool[i]);
    return isPhrase ? joined.join(' ') : joined.join();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = context.strings;
    String tr(String key) => VocabularyStrings.text(strings, key);

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: 20.w,
          right: 20.w,
          top: 16.h,
          bottom: MediaQuery.viewInsetsOf(context).bottom + 24.h,
        ),
        child: SingleChildScrollView(
          child: _items.isEmpty
              ? _QuizEmpty(
                  message: tr('quizAddMore'),
                  closeLabel: tr('ankiDone'),
                )
              : _finished
              ? _QuizSummary(
                  right: _correctCount,
                  total: _items.length,
                  title: tr('quizSummaryTitle'),
                  scoreText: tr('quizSummaryScore')
                      .replaceAll('{right}', '$_correctCount')
                      .replaceAll('{total}', '${_items.length}'),
                  doneLabel: tr('ankiDone'),
                  onDone: () => Navigator.of(context).pop(),
                )
              : _buildQuizContent(context, palette, strings, tr),
        ),
      ),
    );
  }

  Widget _buildQuizContent(
    BuildContext context,
    AppPalette palette,
    AppStrings strings,
    String Function(String) tr,
  ) {
    final entry = _current;
    final meaning = _promptMeaning(entry, strings);
    final german = entry.germanText;
    final target = _targetGerman(entry);
    final canMultipleChoice = widget.entries.length >= 2;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                tr('quizTitle'),
                style: AppTextStyles.cardTitle(context),
              ),
            ),
            if (_items.length > 1)
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: palette.surface,
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Text(
                  '${_index + 1} / ${_items.length}',
                  style: AppTextStyles.caption(
                    context,
                  ).copyWith(fontWeight: FontWeight.w700),
                ),
              ),
            IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(SolarIconsOutline.closeCircle),
            ),
          ],
        ),
        SizedBox(height: 8.h),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _ModeChip(
                label: tr('quizModeWrite'),
                icon: SolarIconsOutline.pen,
                selected: _mode == VocabQuizMode.write,
                onTap: () => _switchMode(VocabQuizMode.write),
              ),
              SizedBox(width: 8.w),
              _ModeChip(
                label: tr('quizModeListen'),
                icon: SolarIconsOutline.volumeLoud,
                selected: _mode == VocabQuizMode.listen,
                onTap: () => _switchMode(VocabQuizMode.listen),
              ),
              SizedBox(width: 8.w),
              _ModeChip(
                label: tr('quizModeScramble'),
                icon: SolarIconsOutline.widget,
                selected: _mode == VocabQuizMode.scramble,
                onTap: () => _switchMode(VocabQuizMode.scramble),
              ),
              if (canMultipleChoice) ...[
                SizedBox(width: 8.w),
                _ModeChip(
                  label: tr('quizModeChoice'),
                  icon: SolarIconsOutline.checkSquare,
                  selected: _mode == VocabQuizMode.choice,
                  onTap: () => _switchMode(VocabQuizMode.choice),
                ),
              ],
            ],
          ),
        ),
        SizedBox(height: 16.h),
        // Prompt Card
        Container(
          padding: EdgeInsets.all(18.r),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(20.r),
            border: Border.all(color: palette.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 9.w,
                      vertical: 4.h,
                    ),
                    decoration: BoxDecoration(
                      color: palette.accent.withValues(alpha: .12),
                      borderRadius: BorderRadius.circular(9.r),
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
                  Expanded(
                    child: Text(
                      switch (_mode) {
                        VocabQuizMode.write => tr('quizWritePrompt'),
                        VocabQuizMode.listen => tr('quizListenPrompt'),
                        VocabQuizMode.scramble => tr('quizScramblePrompt'),
                        VocabQuizMode.choice => tr('quizChoicePrompt'),
                      },
                      style: AppTextStyles.caption(context),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12.h),
              if (_mode == VocabQuizMode.listen)
                Center(
                  child: Wrap(
                    spacing: 10.w,
                    alignment: WrapAlignment.center,
                    children: [
                      FilledButton.icon(
                        onPressed: _loadingAudio ? null : () => _speakCurrent(),
                        style: FilledButton.styleFrom(
                          backgroundColor: palette.accent,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14.r),
                          ),
                        ),
                        icon: _loadingAudio
                            ? SizedBox(
                                width: 16.r,
                                height: 16.r,
                                child: const CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Icon(
                                _playing
                                    ? SolarIconsBold.volumeLoud
                                    : SolarIconsOutline.volumeLoud,
                                size: 19.r,
                              ),
                        label: Text(tr('quizPlayAudio')),
                      ),
                      OutlinedButton(
                        onPressed: _loadingAudio
                            ? null
                            : () => _speakCurrent(rate: 0.75),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: palette.border),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14.r),
                          ),
                        ),
                        child: const Text('0.75x'),
                      ),
                    ],
                  ),
                )
              else if (_mode == VocabQuizMode.choice)
                Column(
                  children: [
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(
                        target,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.appName(
                          context,
                        ).copyWith(fontSize: 25.sp),
                      ),
                    ),
                    if (german != null) ...[
                      SizedBox(height: 8.h),
                      ActionChip(
                        onPressed: _loadingAudio
                            ? null
                            : () => _speakCurrent(),
                        avatar: Icon(SolarIconsOutline.volumeLoud, size: 16.r),
                        label: Text(tr('listen')),
                      ),
                    ],
                  ],
                )
              else ...[
                if (meaning.isNotEmpty)
                  Text(
                    meaning,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.cardTitle(
                      context,
                    ).copyWith(fontSize: 20.sp),
                  )
                else if (german != null)
                  Center(
                    child: FilledButton.icon(
                      onPressed: _loadingAudio ? null : () => _speakCurrent(),
                      icon: Icon(SolarIconsOutline.volumeLoud, size: 18.r),
                      label: Text(tr('quizPlayAudio')),
                    ),
                  ),
                if (_revealedHintChars > 0) ...[
                  SizedBox(height: 8.h),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      '${target.substring(0, _revealedHintChars)}${'•' * (target.length - _revealedHintChars)}',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.caption(context).copyWith(
                        color: palette.accent,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ),
                ],
              ],
            ],
          ),
        ),
        SizedBox(height: 14.h),
        if (_result == null) ...[
          if (_mode == VocabQuizMode.write || _mode == VocabQuizMode.listen)
            _buildTypingArea(context, palette, tr, target)
          else if (_mode == VocabQuizMode.scramble)
            _buildScrambleArea(context, palette, tr)
          else
            _buildChoiceArea(context, palette, strings),
        ] else
          _QuizFeedbackCard(
            result: _result!,
            strings: strings,
            tr: tr,
            hasNext: _index + 1 < _items.length,
            onPronounce: () => _speakCurrent(),
            onRetry: _retryCurrent,
            onNext: _nextQuestion,
          ),
      ],
    );
  }

  Widget _buildTypingArea(
    BuildContext context,
    AppPalette palette,
    String Function(String) tr,
    String target,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Directionality(
          textDirection: TextDirection.ltr,
          child: TextField(
            controller: _controller,
            focusNode: _inputFocus,
            autofocus: true,
            textInputAction: TextInputAction.done,
            onSubmitted: (value) {
              if (value.trim().isNotEmpty) _submitTextAnswer(value);
            },
            decoration: InputDecoration(
              hintText: tr('quizInputHint'),
              filled: true,
              fillColor: palette.fieldFill,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15.r),
              ),
              suffixIcon: IconButton(
                onPressed: _revealHint,
                tooltip: tr('quizHint'),
                icon: Icon(
                  SolarIconsOutline.lightbulb,
                  color: palette.accent,
                  size: 20.r,
                ),
              ),
            ),
          ),
        ),
        SizedBox(height: 10.h),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Wrap(
            spacing: 6.w,
            runSpacing: 6.h,
            alignment: WrapAlignment.center,
            children: [
              for (final ch in _umlautKeys)
                ActionChip(
                  label: Text(
                    ch,
                    style: AppTextStyles.fieldLabel(context),
                  ),
                  onPressed: () => _insertCharacter(ch),
                  backgroundColor: palette.card,
                  side: BorderSide(color: palette.border),
                  visualDensity: VisualDensity.compact,
                ),
            ],
          ),
        ),
        SizedBox(height: 14.h),
        SizedBox(
          height: 50.h,
          child: FilledButton(
            onPressed: () {
              if (_controller.text.trim().isNotEmpty) {
                _submitTextAnswer(_controller.text);
              }
            },
            style: FilledButton.styleFrom(
              backgroundColor: palette.accent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15.r),
              ),
            ),
            child: Text(tr('quizCheck')),
          ),
        ),
      ],
    );
  }

  Widget _buildScrambleArea(
    BuildContext context,
    AppPalette palette,
    String Function(String) tr,
  ) {
    final assembled = _assembledScramble();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          constraints: BoxConstraints(minHeight: 56.h),
          padding: EdgeInsets.all(12.r),
          decoration: BoxDecoration(
            color: palette.fieldFill,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: palette.border),
          ),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: _pickedTileIndices.isEmpty
                ? Center(
                    child: Text(
                      tr('quizInputHint'),
                      style: AppTextStyles.caption(
                        context,
                      ).copyWith(color: palette.hint),
                    ),
                  )
                : Wrap(
                    spacing: 6.w,
                    runSpacing: 6.h,
                    children: [
                      for (var pos = 0; pos < _pickedTileIndices.length; pos++)
                        ActionChip(
                          label: Text(_scramblePool[_pickedTileIndices[pos]]),
                          onPressed: () {
                            setState(() {
                              final next = [..._pickedTileIndices]
                                ..removeAt(pos);
                              _pickedTileIndices = next;
                            });
                          },
                          backgroundColor: palette.accent.withValues(
                            alpha: .12,
                          ),
                          side: BorderSide(color: palette.accent),
                        ),
                    ],
                  ),
          ),
        ),
        SizedBox(height: 12.h),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            alignment: WrapAlignment.center,
            children: [
              for (var i = 0; i < _scramblePool.length; i++)
                if (!_pickedTileIndices.contains(i))
                  ActionChip(
                    label: Text(
                      _scramblePool[i],
                      style: AppTextStyles.fieldLabel(context),
                    ),
                    onPressed: () {
                      setState(() {
                        _pickedTileIndices = [..._pickedTileIndices, i];
                      });
                    },
                    backgroundColor: palette.card,
                    side: BorderSide(color: palette.border),
                  ),
            ],
          ),
        ),
        SizedBox(height: 14.h),
        Row(
          children: [
            OutlinedButton(
              onPressed: _pickedTileIndices.isEmpty
                  ? null
                  : () => setState(() => _pickedTileIndices = []),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: palette.border),
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14.r),
                ),
              ),
              child: Text(tr('quizClear')),
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: SizedBox(
                height: 50.h,
                child: FilledButton(
                  onPressed: assembled.trim().isEmpty
                      ? null
                      : () => _submitTextAnswer(assembled),
                  style: FilledButton.styleFrom(
                    backgroundColor: palette.accent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15.r),
                    ),
                  ),
                  child: Text(tr('quizCheck')),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildChoiceArea(
    BuildContext context,
    AppPalette palette,
    AppStrings strings,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < _choiceOptions.length; i++) ...[
          Builder(
            builder: (context) {
              final option = _choiceOptions[i];
              final label = _promptMeaning(option, strings);
              final display = label.isNotEmpty ? label : option.text;
              final selected = _pickedChoice == i;
              return Padding(
                padding: EdgeInsets.only(bottom: 10.h),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16.r),
                  onTap: () => _pickChoiceOption(i),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 14.h,
                    ),
                    decoration: BoxDecoration(
                      color: selected
                          ? palette.accent.withValues(alpha: .12)
                          : palette.card,
                      borderRadius: BorderRadius.circular(16.r),
                      border: Border.all(
                        color: selected ? palette.accent : palette.border,
                      ),
                    ),
                    child: Text(
                      display,
                      style: AppTextStyles.fieldText(context),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ],
    );
  }
}

class _ModeChip extends StatelessWidget {
  const _ModeChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    return ChoiceChip(
      avatar: Icon(
        icon,
        size: 15.r,
        color: selected ? palette.accent : palette.textSecondary,
      ),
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

class _QuizFeedbackCard extends StatefulWidget {
  const _QuizFeedbackCard({
    required this.result,
    required this.strings,
    required this.tr,
    required this.hasNext,
    required this.onPronounce,
    required this.onRetry,
    required this.onNext,
  });

  final VocabCheckResult result;
  final AppStrings strings;
  final String Function(String) tr;
  final bool hasNext;
  final VoidCallback onPronounce;
  final VoidCallback onRetry;
  final VoidCallback onNext;

  @override
  State<_QuizFeedbackCard> createState() => _QuizFeedbackCardState();
}

class _QuizFeedbackCardState extends State<_QuizFeedbackCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entryController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 500),
  )..forward();

  @override
  void dispose() {
    _entryController.dispose();
    super.dispose();
  }

  String _describeMistake(MistakeDetail detail) {
    final tr = widget.tr;
    return switch (detail.type) {
      MistakeIssueType.wrongArticle => tr('quizWrongArticle')
          .replaceAll('{a}', detail.actual)
          .replaceAll('{e}', detail.expected),
      MistakeIssueType.missingArticle => tr(
        'quizMissingArticle',
      ).replaceAll('{e}', detail.expected),
      MistakeIssueType.capitalization => tr('quizCapitalization')
          .replaceAll('{a}', detail.actual)
          .replaceAll('{e}', detail.expected),
      MistakeIssueType.umlautOrEszett => tr('quizUmlaut')
          .replaceAll('{a}', detail.actual)
          .replaceAll('{e}', detail.expected),
      MistakeIssueType.wordMismatch => tr('quizWordMismatch')
          .replaceAll('{i}', '${detail.wordIndex}')
          .replaceAll('{a}', detail.actual)
          .replaceAll('{e}', detail.expected),
      MistakeIssueType.missingWord => tr('quizMissingWord')
          .replaceAll('{i}', '${detail.wordIndex}')
          .replaceAll('{e}', detail.expected),
      MistakeIssueType.extraWord => tr('quizExtraWord')
          .replaceAll('{i}', '${detail.wordIndex}')
          .replaceAll('{a}', detail.actual),
      MistakeIssueType.spelling => tr('quizSpelling'),
    };
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final tr = widget.tr;
    final isRight = widget.result.isCorrect;

    return AnimatedBuilder(
      animation: _entryController,
      builder: (context, child) {
        final t = Curves.easeOutBack.transform(_entryController.value);
        final shake = !isRight
            ? math.sin(_entryController.value * math.pi * 4) *
                  (1 - _entryController.value) *
                  8
            : 0.0;
        return Transform.translate(
          offset: Offset(shake, (1 - t) * 16),
          child: Transform.scale(scale: 0.94 + 0.06 * t, child: child),
        );
      },
      child: Container(
        padding: EdgeInsets.all(18.r),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isRight
                ? [
                    AppColors.success.withValues(alpha: .16),
                    AppColors.gold.withValues(alpha: .08),
                  ]
                : [
                    palette.error.withValues(alpha: .12),
                    palette.card,
                  ],
          ),
          borderRadius: BorderRadius.circular(22.r),
          border: Border.all(
            color: isRight
                ? AppColors.success.withValues(alpha: .65)
                : palette.error.withValues(alpha: .55),
            width: 1.5,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (isRight) ...[
              Center(
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 86.r,
                      height: 86.r,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.success.withValues(alpha: .10),
                      ),
                    ),
                    DrawnCheck(size: 72.r, color: AppColors.success),
                  ],
                ),
              ),
              SizedBox(height: 12.h),
              Text(
                tr('quizCorrectTitle'),
                textAlign: TextAlign.center,
                style: AppTextStyles.cardTitle(
                  context,
                ).copyWith(color: AppColors.success),
              ),
              SizedBox(height: 4.h),
              Text(
                tr('quizCorrectSub'),
                textAlign: TextAlign.center,
                style: AppTextStyles.caption(context),
              ),
              SizedBox(height: 10.h),
              Center(
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 14.w,
                      vertical: 8.h,
                    ),
                    decoration: BoxDecoration(
                      color: palette.card,
                      borderRadius: BorderRadius.circular(14.r),
                      border: Border.all(
                        color: AppColors.success.withValues(alpha: .4),
                      ),
                    ),
                    child: Text(
                      widget.result.expected,
                      style: AppTextStyles.fieldLabel(
                        context,
                      ).copyWith(fontSize: 17.sp),
                    ),
                  ),
                ),
              ),
            ] else ...[
              Row(
                children: [
                  Container(
                    width: 42.r,
                    height: 42.r,
                    decoration: BoxDecoration(
                      color: palette.error.withValues(alpha: .14),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      SolarIconsBold.closeCircle,
                      color: palette.error,
                      size: 24.r,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Text(
                      tr('quizWrongTitle'),
                      style: AppTextStyles.fieldLabel(
                        context,
                      ).copyWith(color: palette.error, fontSize: 15.sp),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 14.h),
              Text(
                tr('quizYourAnswer'),
                style: AppTextStyles.caption(
                  context,
                ).copyWith(fontWeight: FontWeight.w700),
              ),
              SizedBox(height: 4.h),
              _DiffPill(
                diff: widget.result.actualDiff,
                isExpected: false,
                fallbackText: widget.result.actual,
              ),
              SizedBox(height: 10.h),
              Text(
                tr('quizCorrectAnswer'),
                style: AppTextStyles.caption(
                  context,
                ).copyWith(fontWeight: FontWeight.w700),
              ),
              SizedBox(height: 4.h),
              _DiffPill(
                diff: widget.result.expectedDiff,
                isExpected: true,
                fallbackText: widget.result.expected,
              ),
              if (widget.result.mistakes.isNotEmpty) ...[
                SizedBox(height: 12.h),
                Text(
                  tr('quizMistakeWhere'),
                  style: AppTextStyles.caption(context).copyWith(
                    color: palette.error,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 6.h),
                for (final mistake in widget.result.mistakes)
                  Padding(
                    padding: EdgeInsets.only(bottom: 4.h),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          SolarIconsOutline.infoCircle,
                          size: 15.r,
                          color: palette.error,
                        ),
                        SizedBox(width: 6.w),
                        Expanded(
                          child: Text(
                            _describeMistake(mistake),
                            style: AppTextStyles.caption(
                              context,
                            ).copyWith(color: palette.text),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ],
            SizedBox(height: 14.h),
            Row(
              children: [
                IconButton.outlined(
                  onPressed: widget.onPronounce,
                  tooltip: tr('listen'),
                  icon: Icon(SolarIconsOutline.volumeLoud, size: 20.r),
                ),
                if (!isRight) ...[
                  SizedBox(width: 8.w),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: widget.onRetry,
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: palette.border),
                        padding: EdgeInsets.symmetric(vertical: 13.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14.r),
                        ),
                      ),
                      child: Text(
                        tr('quizTryAgain'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
                SizedBox(width: 8.w),
                Expanded(
                  child: FilledButton(
                    onPressed: widget.onNext,
                    style: FilledButton.styleFrom(
                      backgroundColor: isRight
                          ? AppColors.success
                          : palette.accent,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 13.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14.r),
                      ),
                    ),
                    child: Text(
                      widget.hasNext ? tr('quizNext') : tr('quizFinish'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DiffPill extends StatelessWidget {
  const _DiffPill({
    required this.diff,
    required this.isExpected,
    required this.fallbackText,
  });

  final List<DiffChar> diff;
  final bool isExpected;
  final String fallbackText;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(
          color: isExpected
              ? AppColors.success.withValues(alpha: .4)
              : palette.error.withValues(alpha: .35),
        ),
      ),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: diff.isEmpty
            ? Text(
                fallbackText.isEmpty ? '—' : fallbackText,
                style: AppTextStyles.fieldText(context),
              )
            : Text.rich(
                TextSpan(
                  children: [
                    for (final item in diff)
                      TextSpan(
                        text: item.char,
                        style: AppTextStyles.fieldLabel(context).copyWith(
                          fontSize: 16.sp,
                          color: item.kind == DiffKind.equal
                              ? palette.text
                              : isExpected
                              ? AppColors.success
                              : palette.error,
                          backgroundColor: item.kind == DiffKind.equal
                              ? null
                              : (isExpected ? AppColors.success : palette.error)
                                    .withValues(alpha: .16),
                          decoration: !isExpected && item.kind != DiffKind.equal
                              ? TextDecoration.underline
                              : null,
                        ),
                      ),
                  ],
                ),
              ),
      ),
    );
  }
}

class _QuizEmpty extends StatelessWidget {
  const _QuizEmpty({required this.message, required this.closeLabel});

  final String message;
  final String closeLabel;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(height: 12.h),
        Text(
          message,
          textAlign: TextAlign.center,
          style: AppTextStyles.cardTitle(context),
        ),
        SizedBox(height: 18.h),
        FilledButton(
          onPressed: () => Navigator.pop(context),
          child: Text(closeLabel),
        ),
      ],
    );
  }
}

class _QuizSummary extends StatelessWidget {
  const _QuizSummary({
    required this.right,
    required this.total,
    required this.title,
    required this.scoreText,
    required this.doneLabel,
    required this.onDone,
  });

  final int right;
  final int total;
  final String title;
  final String scoreText;
  final String doneLabel;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(height: 8.h),
        DrawnCheck(size: 82.r, color: AppColors.success),
        SizedBox(height: 14.h),
        Text(title, style: AppTextStyles.cardTitle(context)),
        SizedBox(height: 6.h),
        Text(
          scoreText,
          style: AppTextStyles.fieldLabel(
            context,
          ).copyWith(color: palette.accent, fontSize: 16.sp),
        ),
        SizedBox(height: 20.h),
        SizedBox(
          width: double.infinity,
          height: 50.h,
          child: FilledButton(
            onPressed: onDone,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.success,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15.r),
              ),
            ),
            child: Text(doneLabel),
          ),
        ),
      ],
    );
  }
}
