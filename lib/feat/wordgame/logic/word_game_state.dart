import '../../vocabulary/data/vocab_answer_checker.dart';
import '../data/models/word_card.dart';
import '../data/models/word_progress.dart';

enum WordGamePhase { menu, playing, summary }

enum AnswerFeedback { none, correct, wrong }

enum CardStage { learn, recall }

class SessionCard {
  const SessionCard({
    required this.word,
    required this.stage,
    this.wasFresh = false,
    this.practice = false,
  });

  final WordCard word;
  final CardStage stage;
  final bool wasFresh;
  final bool practice;

  SessionCard copyWith({CardStage? stage}) {
    return SessionCard(
      word: word,
      stage: stage ?? this.stage,
      wasFresh: wasFresh,
      practice: practice,
    );
  }
}

class WordGameState {
  const WordGameState({
    this.loading = true,
    this.words = const [],
    this.progress = const {},
    this.phase = WordGamePhase.menu,
    this.categoryKey,
    this.queue = const [],
    this.total = 0,
    this.feedback = AnswerFeedback.none,
    this.lastCheck,
    this.hintLevel = 0,
    this.lives = maxLives,
    this.score = 0,
    this.combo = 0,
    this.bestCombo = 0,
    this.correctCount = 0,
    this.wrongCount = 0,
    this.learnedIds = const {},
    this.missed = const [],
    this.throwSeed = 0,
    this.startedAt,
    this.finishedAt,
  });

  static const int maxLives = 5;

  final bool loading;
  final List<WordCard> words;
  final Map<String, WordProgress> progress;
  final WordGamePhase phase;
  final String? categoryKey;
  final List<SessionCard> queue;
  final int total;
  final AnswerFeedback feedback;
  final VocabCheckResult? lastCheck;
  final int hintLevel;
  final int lives;
  final int score;
  final int combo;
  final int bestCombo;
  final int correctCount;
  final int wrongCount;
  final Set<String> learnedIds;
  final List<WordCard> missed;
  final int throwSeed;
  final DateTime? startedAt;
  final DateTime? finishedAt;

  SessionCard? get current => queue.isEmpty ? null : queue.first;

  int get remaining => queue.length;

  int get sessionMinutes {
    final start = startedAt;
    if (start == null) return 0;
    final end = finishedAt ?? DateTime.now();
    final seconds = end.difference(start).inSeconds;
    return seconds <= 0 ? 0 : (seconds / 60).ceil();
  }

  double get accuracy {
    final answered = correctCount + wrongCount;
    return answered == 0 ? 0 : correctCount / answered;
  }

  int masteredCount() => [
    for (final p in progress.values)
      if (p.isMastered) p,
  ].length;

  int learnedCount() => [
    for (final p in progress.values)
      if (!p.isFresh) p,
  ].length;

  int dueCount(DateTime now, {String? category}) {
    final byId = {for (final w in words) w.id: w};
    var count = 0;
    for (final p in progress.values) {
      if (!p.isDue(now)) continue;
      final word = byId[p.wordId];
      if (word == null) continue;
      if (category != null && word.category != category) continue;
      count++;
    }
    return count;
  }

  int totalIn(String category) => [
    for (final w in words)
      if (w.category == category) w,
  ].length;

  int learnedIn(String category) {
    var count = 0;
    for (final w in words) {
      if (w.category != category) continue;
      final p = progress[w.id];
      if (p != null && !p.isFresh) count++;
    }
    return count;
  }

  int masteredIn(String category) {
    var count = 0;
    for (final w in words) {
      if (w.category != category) continue;
      final p = progress[w.id];
      if (p != null && p.isMastered) count++;
    }
    return count;
  }

  WordGameState copyWith({
    bool? loading,
    List<WordCard>? words,
    Map<String, WordProgress>? progress,
    WordGamePhase? phase,
    String? categoryKey,
    bool clearCategory = false,
    List<SessionCard>? queue,
    int? total,
    AnswerFeedback? feedback,
    VocabCheckResult? lastCheck,
    bool clearCheck = false,
    int? hintLevel,
    int? lives,
    int? score,
    int? combo,
    int? bestCombo,
    int? correctCount,
    int? wrongCount,
    Set<String>? learnedIds,
    List<WordCard>? missed,
    int? throwSeed,
    DateTime? startedAt,
    DateTime? finishedAt,
    bool clearFinished = false,
  }) {
    return WordGameState(
      loading: loading ?? this.loading,
      words: words ?? this.words,
      progress: progress ?? this.progress,
      phase: phase ?? this.phase,
      categoryKey: clearCategory ? null : (categoryKey ?? this.categoryKey),
      queue: queue ?? this.queue,
      total: total ?? this.total,
      feedback: feedback ?? this.feedback,
      lastCheck: clearCheck ? null : (lastCheck ?? this.lastCheck),
      hintLevel: hintLevel ?? this.hintLevel,
      lives: lives ?? this.lives,
      score: score ?? this.score,
      combo: combo ?? this.combo,
      bestCombo: bestCombo ?? this.bestCombo,
      correctCount: correctCount ?? this.correctCount,
      wrongCount: wrongCount ?? this.wrongCount,
      learnedIds: learnedIds ?? this.learnedIds,
      missed: missed ?? this.missed,
      throwSeed: throwSeed ?? this.throwSeed,
      startedAt: startedAt ?? this.startedAt,
      finishedAt: clearFinished ? null : (finishedAt ?? this.finishedAt),
    );
  }
}
