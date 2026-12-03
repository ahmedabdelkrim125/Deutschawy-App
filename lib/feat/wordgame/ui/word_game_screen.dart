import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/localization/app_strings.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/utils/responsive_extension.dart';
import '../../vocabulary/data/repo/german_pronunciation_player.dart';
import '../../vocabulary/data/repo/vocab_repo.dart';
import '../logic/word_game_cubit.dart';
import '../logic/word_game_state.dart';
import 'widgets/answer_bar.dart';
import 'widgets/discard_pile.dart';
import 'widgets/game_hud.dart';
import 'widgets/session_summary.dart';
import 'widgets/thrown_card.dart';
import 'widgets/word_card_face.dart';

class WordGameScreen extends StatefulWidget {
  const WordGameScreen({
    super.key,
    required this.onSessionDone,
    required this.onPlayAgain,
  });

  final ValueChanged<int> onSessionDone;
  final VoidCallback onPlayAgain;

  @override
  State<WordGameScreen> createState() => _WordGameScreenState();
}

class _WordGameScreenState extends State<WordGameScreen> {
  late final GermanPronunciationPlayer _player;
  int _shakeToken = 0;
  bool _exiting = false;
  bool _reported = false;
  Timer? _advance;

  @override
  void initState() {
    super.initState();
    final repo = VocabRepo();
    _player = GermanPronunciationPlayer(
      fetchAudio: repo.fetchNaturalPronunciation,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final card = context.read<WordGameCubit>().state.current;
      if (card != null && card.stage == CardStage.learn) {
        _speak(card.word.german);
      }
    });
  }

  @override
  void dispose() {
    _advance?.cancel();
    _player.dispose();
    super.dispose();
  }

  void _speak(String german) {
    unawaited(_player.speak(german));
  }

  void _onState(BuildContext context, WordGameState state) {
    if (state.phase == WordGamePhase.summary) {
      if (!_reported) {
        _reported = true;
        HapticFeedback.mediumImpact();
        widget.onSessionDone(state.sessionMinutes);
      }
      return;
    }
    final card = state.current;
    if (card == null) return;

    if (state.feedback == AnswerFeedback.correct) {
      HapticFeedback.lightImpact();
      setState(() => _exiting = true);
      _speak(card.word.german);
      _advance?.cancel();
      _advance = Timer(const Duration(milliseconds: 1100), () {
        if (!mounted) return;
        setState(() => _exiting = false);
        context.read<WordGameCubit>().next();
      });
    } else if (state.feedback == AnswerFeedback.wrong) {
      HapticFeedback.heavyImpact();
      setState(() => _shakeToken++);
      Timer(const Duration(milliseconds: 500), () {
        if (mounted) _speak(card.word.german);
      });
    } else if (card.stage == CardStage.learn) {
      _speak(card.word.german);
    }
  }

  bool _listen(WordGameState previous, WordGameState current) {
    return previous.phase != current.phase ||
        previous.feedback != current.feedback ||
        previous.throwSeed != current.throwSeed;
  }

  void _playAgain() {
    setState(() {
      _reported = false;
      _exiting = false;
    });
    widget.onPlayAgain();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = context.strings;
    final cubit = context.read<WordGameCubit>();

    return Scaffold(
      backgroundColor: palette.background,
      body: SafeArea(
        child: AdaptiveContentWrapper(
          child: BlocConsumer<WordGameCubit, WordGameState>(
            listenWhen: _listen,
            listener: _onState,
            builder: (context, state) {
              if (state.phase == WordGamePhase.summary) {
                return SessionSummary(
                  state: state,
                  strings: strings,
                  onListen: _speak,
                  onPlayAgain: _playAgain,
                  onBack: () {
                    cubit.backToMenu();
                    Navigator.of(context).maybePop();
                  },
                );
              }
              final card = state.current;
              if (card == null) {
                return const SizedBox.shrink();
              }
              final locked = state.feedback != AnswerFeedback.none;
              return Column(
                children: [
                  GameHud(
                    state: state,
                    onClose: () => Navigator.of(context).maybePop(),
                  ),
                  Expanded(
                    child: Stack(
                      children: [
                        PositionedDirectional(
                          start: 16,
                          bottom: 8,
                          child: DiscardPile(count: state.total - state.remaining),
                        ),
                        Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 12,
                            ),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: SizedBox(
                                width: 380,
                                child: ThrownCard(
                                  key: ValueKey(
                                    '${state.throwSeed}-${card.word.id}-${card.stage.name}',
                                  ),
                                  seed: state.throwSeed,
                                  exiting: _exiting,
                                  shakeToken: _shakeToken,
                                  child: WordCardFace(
                                    card: card,
                                    feedback: state.feedback,
                                    check: state.lastCheck,
                                    hintLevel: state.hintLevel,
                                    strings: strings,
                                    onListen: () => _speak(card.word.german),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  AnswerBar(
                    resetToken: state.throwSeed,
                    strings: strings,
                    locked: locked,
                    showNext: state.feedback == AnswerFeedback.wrong,
                    hintEnabled: card.stage == CardStage.recall,
                    onSubmit: cubit.submit,
                    onNext: cubit.next,
                    onHint: cubit.useHint,
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
