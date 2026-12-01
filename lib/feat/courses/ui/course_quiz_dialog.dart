import 'package:flutter/material.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../../core/const/app_text_styles.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/utils/responsive_extension.dart';
import '../data/models/course_lesson.dart';
import 'course_strings.dart';

class CourseQuizDialog extends StatefulWidget {
  const CourseQuizDialog({
    super.key,
    required this.levelId,
    required this.lesson,
    required this.onSubmit,
  });

  final String levelId;
  final CourseLesson lesson;
  final Future<bool> Function(int scorePercent) onSubmit;

  @override
  State<CourseQuizDialog> createState() => _CourseQuizDialogState();
}

class _CourseQuizDialogState extends State<CourseQuizDialog> {
  late final List<_QuizQuestion> _questions = _questionsFor(
    widget.levelId,
    widget.lesson.videoId,
  );
  int _questionIndex = 0;
  int? _selectedAnswer;
  int _correctAnswers = 0;
  int? _score;
  bool? _passed;
  bool _submitting = false;

  Future<void> _next() async {
    if (_selectedAnswer == null || _submitting) return;
    final correct = _selectedAnswer == _questions[_questionIndex].correctAnswer;
    if (_questionIndex < _questions.length - 1) {
      setState(() {
        if (correct) _correctAnswers++;
        _questionIndex++;
        _selectedAnswer = null;
      });
      return;
    }

    final totalCorrect = _correctAnswers + (correct ? 1 : 0);
    final score = (totalCorrect * 100 / _questions.length).round();
    setState(() => _submitting = true);
    try {
      final passed = await widget.onSubmit(score);
      if (mounted) {
        setState(() {
          _score = score;
          _passed = passed;
          _submitting = false;
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() => _submitting = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.toString())));
      }
    }
  }

  void _retry() {
    setState(() {
      _questionIndex = 0;
      _selectedAnswer = null;
      _correctAnswers = 0;
      _score = null;
      _passed = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final strings = CourseStrings.of(context);
    final palette = context.colors;
    final resultVisible = _score != null;
    final question = _questions[_questionIndex];

    return AlertDialog(
      backgroundColor: palette.card,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22.r)),
      title: Text(
        strings.quizTitle,
        style: AppTextStyles.cardTitle(context).copyWith(fontSize: 19.sp),
      ),
      content: SizedBox(
        width: 420.w,
        child: resultVisible
            ? _QuizResult(
                score: _score!,
                passed: _passed ?? false,
                strings: strings,
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${strings.quizQuestion} ${_questionIndex + 1}/${_questions.length}',
                    style: AppTextStyles.caption(context),
                  ),
                  SizedBox(height: 12.h),
                  Text(
                    question.prompt,
                    style: AppTextStyles.fieldLabel(
                      context,
                    ).copyWith(fontSize: 16.sp, fontWeight: FontWeight.w700),
                  ),
                  SizedBox(height: 10.h),
                  for (var index = 0; index < question.options.length; index++)
                    Padding(
                      padding: EdgeInsets.only(bottom: 7.h),
                      child: _AnswerOption(
                        text: question.options[index],
                        selected: _selectedAnswer == index,
                        onTap: () => setState(() => _selectedAnswer = index),
                      ),
                    ),
                ],
              ),
      ),
      actions: resultVisible
          ? [
              if (!(_passed ?? false))
                TextButton(onPressed: _retry, child: Text(strings.quizRetry)),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(_passed ?? false),
                style: FilledButton.styleFrom(
                  backgroundColor: palette.accent,
                  foregroundColor: Colors.white,
                ),
                child: Text(_passed! ? strings.quizContinue : strings.cancel),
              ),
            ]
          : [
              TextButton(
                onPressed: _submitting
                    ? null
                    : () => Navigator.of(context).pop(false),
                child: Text(strings.cancel),
              ),
              FilledButton(
                onPressed: _selectedAnswer == null || _submitting
                    ? null
                    : _next,
                style: FilledButton.styleFrom(
                  backgroundColor: palette.accent,
                  foregroundColor: Colors.white,
                ),
                child: _submitting
                    ? SizedBox(
                        width: 18.r,
                        height: 18.r,
                        child: const CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        _questionIndex == _questions.length - 1
                            ? strings.quizSubmit
                            : strings.quizNext,
                      ),
              ),
            ],
    );
  }

  List<_QuizQuestion> _questionsFor(String levelId, String videoId) {
    final lowerId = levelId.toLowerCase();
    final pool = lowerId.endsWith('b1')
        ? _b1Questions
        : lowerId.endsWith('a2')
        ? _a2Questions
        : _a1Questions;
    final seed = videoId.codeUnits.fold<int>(0, (sum, value) => sum + value);
    final start = seed % (pool.length - 4);
    return [for (var index = 0; index < 5; index++) pool[start + index]];
  }
}

class _QuizResult extends StatelessWidget {
  const _QuizResult({
    required this.score,
    required this.passed,
    required this.strings,
  });

  final int score;
  final bool passed;
  final CourseStrings strings;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          passed ? SolarIconsBold.verifiedCheck : SolarIconsOutline.refresh,
          color: passed ? palette.accent : palette.textSecondary,
          size: 46.r,
        ),
        SizedBox(height: 10.h),
        Text(
          '${strings.quizScore}: $score%',
          style: AppTextStyles.fieldLabel(context).copyWith(fontSize: 17.sp),
        ),
        SizedBox(height: 6.h),
        Text(
          passed ? strings.quizPassed : strings.quizFailed,
          textAlign: TextAlign.center,
          style: AppTextStyles.caption(context),
        ),
      ],
    );
  }
}

class _AnswerOption extends StatelessWidget {
  const _AnswerOption({
    required this.text,
    required this.selected,
    required this.onTap,
  });

  final String text;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    return Material(
      color: selected ? palette.accent.withValues(alpha: .09) : palette.surface,
      borderRadius: BorderRadius.circular(12.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.r),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(
              color: selected ? palette.accent : palette.border,
            ),
          ),
          child: Row(
            children: [
              Icon(
                selected
                    ? SolarIconsBold.recordCircle
                    : SolarIconsOutline.recordCircle,
                color: selected ? palette.accent : palette.hint,
                size: 19.r,
              ),
              SizedBox(width: 9.w),
              Expanded(
                child: Text(
                  text,
                  style: AppTextStyles.fieldText(context).copyWith(
                    color: selected ? palette.accent : palette.text,
                    fontSize: 13.sp,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuizQuestion {
  const _QuizQuestion(this.prompt, this.options, this.correctAnswer);

  final String prompt;
  final List<String> options;
  final int correctAnswer;
}

const _a1Questions = [
  _QuizQuestion('Wie sagst du: „My name is Anna“?', [
    'Ich bin Anna.',
    'Ich heiße Anna.',
    'Ich komme Anna.',
  ], 1),
  _QuizQuestion('Er ___ aus Berlin.', ['kommen', 'komme', 'kommt'], 2),
  _QuizQuestion('Was ist der Plural von „das Buch“?', [
    'die Buche',
    'die Bücher',
    'die Buchs',
  ], 1),
  _QuizQuestion('Welche Begrüßung passt am Morgen?', [
    'Guten Morgen!',
    'Gute Nacht!',
    'Auf Wiedersehen!',
  ], 0),
  _QuizQuestion('Ich habe ___ Apfel.', ['ein', 'einen', 'eine'], 1),
  _QuizQuestion('Wie antwortest du auf „Wo wohnst du?“', [
    'Ich wohne in Kairo.',
    'Ich bin Kairo.',
    'Ich heiße Kairo.',
  ], 0),
  _QuizQuestion('08:00 Uhr — wie spät ist es?', [
    'Es ist acht Uhr.',
    'Es ist halb acht.',
    'Es ist acht Minuten.',
  ], 0),
];

const _a2Questions = [
  _QuizQuestion('Ich ___ gestern einen Film gesehen.', [
    'bin',
    'habe',
    'werde',
  ], 1),
  _QuizQuestion('Ich spreche mit ___ Freundin.', [
    'meine',
    'meiner',
    'meinen',
  ], 1),
  _QuizQuestion('Heute ist es ___ als gestern.', [
    'warm',
    'wärmer',
    'am warm',
  ], 1),
  _QuizQuestion('Wenn ich Zeit ___, besuche ich dich.', [
    'habe',
    'hat',
    'haben',
  ], 0),
  _QuizQuestion('Wir fahren ___ dem Bus zur Arbeit.', [
    'mit',
    'für',
    'ohne',
  ], 0),
  _QuizQuestion('Sie hat die Hausaufgaben schon ___.', [
    'gemacht',
    'machen',
    'machte',
  ], 0),
  _QuizQuestion('Ich interessiere mich ___ Musik.', ['an', 'für', 'mit'], 1),
];

const _b1Questions = [
  _QuizQuestion('Ich bleibe zu Hause, weil ich krank ___.', [
    'bin',
    'ist',
    'warum',
  ], 0),
  _QuizQuestion('Wenn ich mehr Zeit hätte, ___ ich mehr lesen.', [
    'werde',
    'würde',
    'wurde',
  ], 1),
  _QuizQuestion('Das ist der Mann, ___ nebenan wohnt.', [
    'den',
    'der',
    'dem',
  ], 1),
  _QuizQuestion('Obwohl es regnet, ___ wir spazieren.', [
    'gehen',
    'weil',
    'dass',
  ], 0),
  _QuizQuestion('Der Brief ___ gestern geschrieben.', [
    'wird',
    'wurde',
    'hat',
  ], 1),
  _QuizQuestion('Er sagt, ___ er später kommt.', ['dass', 'weil', 'obwohl'], 0),
  _QuizQuestion('Ich freue mich ___ den Urlaub.', ['auf', 'über', 'mit'], 0),
];
