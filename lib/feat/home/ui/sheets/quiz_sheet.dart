import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/const/app_colors.dart';
import '../../../../core/const/app_text_styles.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/localization/home_strings.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/responsive_extension.dart';
import '../../data/models/vocab_word.dart';
import '../../logic/home_cubit.dart';
import '../widgets/home_ui.dart';

class _Question {
  const _Question(this.word, this.options, this.correct);

  final VocabWord word;
  final List<VocabWord> options;
  final int correct;
}

class QuizSheet extends StatefulWidget {
  const QuizSheet({super.key});

  @override
  State<QuizSheet> createState() => _QuizSheetState();
}

class _QuizSheetState extends State<QuizSheet> {
  static const int _total = 5;

  late final List<_Question> _questions = _build();
  int _index = 0;
  int _score = 0;
  int? _picked;
  bool _finished = false;

  List<_Question> _build() {
    final random = Random();
    final pool = [...VocabWord.all]..shuffle(random);
    return [
      for (final word in pool.take(_total))
        () {
          final others = [...VocabWord.all]
            ..removeWhere((w) => w.id == word.id)
            ..shuffle(random);
          final options = [word, ...others.take(2)]..shuffle(random);
          return _Question(word, options, options.indexOf(word));
        }(),
    ];
  }

  void _pick(int i) {
    if (_picked != null) return;
    setState(() {
      _picked = i;
      if (i == _questions[_index].correct) _score++;
    });
  }

  Future<void> _next() async {
    if (_index < _total - 1) {
      setState(() {
        _index++;
        _picked = null;
      });
      return;
    }
    await context.read<HomeCubit>().completeQuiz();
    if (mounted) setState(() => _finished = true);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = context.strings;

    if (_finished) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: 8.h),
          Icon(
            _score >= 4
                ? Icons.emoji_events_rounded
                : Icons.thumb_up_alt_rounded,
            size: 56.r,
            color: palette.gold,
          ),
          SizedBox(height: 12.h),
          Text(
            strings.quizResult(_score, _total),
            textAlign: TextAlign.center,
            style: AppTextStyles.cardTitle(context),
          ),
          SizedBox(height: 22.h),
          HomeButton(
            label: strings.quizClose,
            onTap: () => Navigator.of(context).pop(),
          ),
        ],
      );
    }

    final q = _questions[_index];
    final answered = _picked != null;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                strings.quizTitle,
                style: AppTextStyles.cardTitle(context),
              ),
            ),
            Text(
              strings.quizProgress(_index + 1, _total),
              style: AppTextStyles.caption(context),
            ),
          ],
        ),
        SizedBox(height: 6.h),
        Text(strings.quizQuestion, style: AppTextStyles.caption(context)),
        SizedBox(height: 16.h),
        Center(
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              q.word.full,
              style: AppTextStyles.appName(context).copyWith(fontSize: 32.sp),
            ),
          ),
        ),
        SizedBox(height: 18.h),
        for (var i = 0; i < q.options.length; i++) ...[
          _Option(
            label: q.options[i].meaning(strings.code),
            state: !answered
                ? _OptionState.idle
                : i == q.correct
                ? _OptionState.right
                : i == _picked
                ? _OptionState.wrong
                : _OptionState.idle,
            onTap: () => _pick(i),
          ),
          SizedBox(height: 10.h),
        ],
        SizedBox(height: 6.h),
        HomeButton(
          label: _index == _total - 1 ? strings.quizFinish : strings.quizNext,
          onTap: answered ? _next : null,
        ),
      ],
    );
  }
}

enum _OptionState { idle, right, wrong }

class _Option extends StatelessWidget {
  const _Option({
    required this.label,
    required this.state,
    required this.onTap,
  });

  final String label;
  final _OptionState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final color = switch (state) {
      _OptionState.right => AppColors.success,
      _OptionState.wrong => palette.error,
      _OptionState.idle => palette.border,
    };

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: state == _OptionState.idle
            ? palette.fieldFill
            : color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: color,
          width: state == _OptionState.idle ? 1 : 1.6,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16.r),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
          child: Row(
            children: [
              Expanded(
                child: Text(label, style: AppTextStyles.fieldText(context)),
              ),
              if (state == _OptionState.right)
                Icon(Icons.check_circle_rounded, color: color, size: 22.r),
              if (state == _OptionState.wrong)
                Icon(Icons.cancel_rounded, color: color, size: 22.r),
            ],
          ),
        ),
      ),
    );
  }
}
