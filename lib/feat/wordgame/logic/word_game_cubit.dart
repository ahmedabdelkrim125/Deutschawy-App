import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../vocabulary/data/vocab_answer_checker.dart';
import '../data/models/word_card.dart';
import '../data/models/word_progress.dart';
import '../data/word_bank.dart';
import '../data/word_game_repo.dart';
import 'word_game_state.dart';

class WordGameCubit extends Cubit<WordGameState> {
  WordGameCubit(this._repo, {WordBank? bank})
    : _bank = bank ?? WordBank.instance,
      super(const WordGameState());

  static const int sessionSize = 12;
  static const int maxDuePerSession = 8;
  static const int requeueGap = 3;

  final WordGameRepo _repo;
  final WordBank _bank;
  final math.Random _random = math.Random();
  Future<void> _saving = Future<void>.value();

  Future<void> load() async {
    final words = await _bank.load();
    final local = await _repo.loadLocal();
    if (isClosed) return;
    emit(state.copyWith(loading: false, words: words, progress: local));
    final merged = await _repo.syncRemote(local);
    if (isClosed || merged == null) return;
    if (state.phase == WordGamePhase.menu) {
      emit(state.copyWith(progress: merged));
    }
  }

  void start(String? categoryKey) {
    final now = DateTime.now();
    final due = <WordCard>[];
    final fresh = <WordCard>[];
    final known = <WordCard>[];
    for (final word in state.words) {
      if (categoryKey != null && word.category != categoryKey) continue;
      final progress = state.progress[word.id];
      if (progress == null || progress.isFresh) {
        fresh.add(word);
      } else if (progress.isDue(now)) {
        due.add(word);
      } else {
        known.add(word);
      }
    }
    due.sort((a, b) {
      final left = state.progress[a.id]?.dueAt ?? now;
      final right = state.progress[b.id]?.dueAt ?? now;
      return left.compareTo(right);
    });
    if (categoryKey == null) fresh.shuffle(_random);
    known.shuffle(_random);

    final picked = <SessionCard>[];
    for (final word in due.take(maxDuePerSession)) {
      picked.add(SessionCard(word: word, stage: CardStage.recall));
    }
    for (final word in fresh) {
      if (picked.length >= sessionSize) break;
      picked.add(
        SessionCard(word: word, stage: CardStage.learn, wasFresh: true),
      );
    }
    for (final word in known) {
      if (picked.length >= sessionSize) break;
      picked.add(
        SessionCard(word: word, stage: CardStage.recall, practice: true),
      );
    }
    if (picked.isEmpty) return;
    picked.shuffle(_random);

    emit(
      WordGameState(
        loading: false,
        words: state.words,
        progress: state.progress,
        phase: WordGamePhase.playing,
        categoryKey: categoryKey,
        queue: picked,
        total: picked.length,
        throwSeed: _random.nextInt(1 << 30),
        startedAt: now,
      ),
    );
  }

  void useHint() {
    final card = state.current;
    if (card == null || state.feedback != AnswerFeedback.none) return;
    if (card.stage == CardStage.learn) return;
    final max = card.word.german.length;
    if (state.hintLevel >= max) return;
    emit(state.copyWith(hintLevel: state.hintLevel + 1));
  }

  void submit(String input) {
    final card = state.current;
    if (card == null || state.feedback != AnswerFeedback.none) return;
    final text = input.trim();
    if (text.isEmpty) return;
    final result = VocabAnswerChecker.check(
      expected: card.word.german,
      userInput: text,
    );
    final now = DateTime.now();
    if (result.isCorrect) {
      _onCorrect(card, result, now);
    } else {
      _onWrong(card, result, now);
    }
  }

  void next() {
    final card = state.current;
    if (card == null || state.feedback == AnswerFeedback.none) return;
    final wasCorrect = state.feedback == AnswerFeedback.correct;
    var queue = state.queue.sublist(1);

    if (card.stage == CardStage.learn) {
      final again = wasCorrect ? card.copyWith(stage: CardStage.recall) : card;
      queue = _insert(queue, again, wasCorrect ? requeueGap : 2);
    } else if (!wasCorrect) {
      queue = _insert(queue, card.copyWith(stage: CardStage.learn), 2);
    }

    if (state.lives <= 0 || queue.isEmpty) {
      emit(
        state.copyWith(
          queue: const [],
          phase: WordGamePhase.summary,
          feedback: AnswerFeedback.none,
          clearCheck: true,
          hintLevel: 0,
          finishedAt: DateTime.now(),
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        queue: queue,
        feedback: AnswerFeedback.none,
        clearCheck: true,
        hintLevel: 0,
        throwSeed: _random.nextInt(1 << 30),
      ),
    );
  }

  void backToMenu() {
    emit(
      WordGameState(
        loading: false,
        words: state.words,
        progress: state.progress,
      ),
    );
  }

  void _onCorrect(SessionCard card, VocabCheckResult result, DateTime now) {
    final hinted = state.hintLevel > 0;
    final recall = card.stage == CardStage.recall;
    var progress = state.progress;

    if (recall && !card.practice) {
      final base =
          progress[card.word.id] ??
          WordProgress(wordId: card.word.id, updatedAt: now);
      final updated = hinted
          ? base.seen(now: now)
          : base.answered(right: true, now: now);
      progress = {...progress, card.word.id: updated};
    }

    final combo = hinted ? 0 : state.combo + 1;
    final bonus = combo > 10 ? 10 : combo;
    final gained = recall ? (hinted ? 4 : 10 + 2 * bonus) : 3;
    final learned = recall && card.wasFresh && !hinted
        ? {...state.learnedIds, card.word.id}
        : state.learnedIds;

    emit(
      state.copyWith(
        progress: progress,
        feedback: AnswerFeedback.correct,
        lastCheck: result,
        score: state.score + gained,
        combo: combo,
        bestCombo: combo > state.bestCombo ? combo : state.bestCombo,
        correctCount: state.correctCount + (recall ? 1 : 0),
        learnedIds: learned,
      ),
    );
    if (recall && !card.practice) _persist({card.word.id});
  }

  void _onWrong(SessionCard card, VocabCheckResult result, DateTime now) {
    final recall = card.stage == CardStage.recall;
    var progress = state.progress;
    var missed = state.missed;

    if (recall) {
      final base =
          progress[card.word.id] ??
          WordProgress(wordId: card.word.id, updatedAt: now);
      progress = {
        ...progress,
        card.word.id: base.answered(right: false, now: now),
      };
      if (!missed.any((word) => word.id == card.word.id)) {
        missed = [...missed, card.word];
      }
    }

    emit(
      state.copyWith(
        progress: progress,
        feedback: AnswerFeedback.wrong,
        lastCheck: result,
        combo: 0,
        lives: recall ? state.lives - 1 : state.lives,
        wrongCount: state.wrongCount + (recall ? 1 : 0),
        missed: missed,
      ),
    );
    if (recall) _persist({card.word.id});
  }

  List<SessionCard> _insert(List<SessionCard> list, SessionCard card, int at) {
    final index = at > list.length ? list.length : at;
    return [...list.sublist(0, index), card, ...list.sublist(index)];
  }

  void _persist(Set<String> ids) {
    final snapshot = Map<String, WordProgress>.of(state.progress);
    _saving = _saving
        .then((_) => _repo.save(snapshot, ids))
        .catchError((Object error) {
          debugPrint('WordGameCubit save failed: $error');
        });
  }
}
