import 'dart:math' as math;

import 'models/vocab_entry.dart';

enum AnkiRating { again, hard, good, easy }

class AnkiOutcome {
  const AnkiOutcome({required this.updatedEntry, required this.interval});

  final VocabEntry updatedEntry;
  final Duration interval;
}

class AnkiScheduler {
  AnkiScheduler._();

  static const int _dayMinutes = 1440;
  static const int _maxIntervalMinutes = 365 * _dayMinutes;

  /// Computes the updated [VocabEntry] and next review [Duration] using an
  /// Anki-inspired SM-2 spaced repetition schedule.
  static AnkiOutcome schedule(
    VocabEntry entry,
    AnkiRating rating, {
    DateTime? now,
  }) {
    final timestamp = now ?? DateTime.now();
    final ease = entry.srsEaseFactor.clamp(1.3, 3.2);
    final prevInterval = entry.srsIntervalMinutes;
    final reps = entry.srsRepetitions;

    int nextMinutes;
    int nextReps;
    double nextEase;
    int nextLapses = entry.srsLapses;
    int nextStreak = entry.correctStreak;

    switch (rating) {
      case AnkiRating.again:
        nextMinutes = entry.lastReviewedAt == null ? 3 : 10;
        nextReps = 0;
        nextEase = math.max(1.3, ease - 0.20);
        nextLapses += 1;
        nextStreak = 0;
      case AnkiRating.hard:
        nextEase = math.max(1.3, ease - 0.15);
        if (reps == 0 || prevInterval < _dayMinutes) {
          nextMinutes = 12 * 60; // 12 hours
        } else {
          nextMinutes = math.max(_dayMinutes, (prevInterval * 1.2).round());
        }
        nextReps = reps + 1;
        nextStreak += 1;
      case AnkiRating.good:
        nextEase = ease;
        if (reps == 0) {
          nextMinutes = _dayMinutes; // 1 day
        } else if (reps == 1) {
          nextMinutes = 3 * _dayMinutes; // 3 days
        } else {
          final base = math.max(prevInterval, _dayMinutes);
          nextMinutes = (base * ease).round();
        }
        nextReps = reps + 1;
        nextStreak += 1;
      case AnkiRating.easy:
        nextEase = math.min(3.2, ease + 0.15);
        if (reps == 0) {
          nextMinutes = 4 * _dayMinutes; // 4 days
        } else {
          final base = math.max(prevInterval, _dayMinutes);
          nextMinutes = math.max(4 * _dayMinutes, (base * ease * 1.3).round());
        }
        nextReps = reps + 1;
        nextStreak += 1;
    }

    nextMinutes = nextMinutes.clamp(1, _maxIntervalMinutes);
    final interval = Duration(minutes: nextMinutes);

    final updated = entry.copyWith(
      srsRepetitions: nextReps,
      srsIntervalMinutes: nextMinutes,
      srsEaseFactor: nextEase,
      srsLapses: nextLapses,
      correctStreak: nextStreak,
      nextReviewAt: timestamp.add(interval),
      lastReviewedAt: timestamp,
    );

    return AnkiOutcome(updatedEntry: updated, interval: interval);
  }

  /// Returns a concise localized preview of the interval for Anki rating buttons.
  static String formatInterval(Duration duration, String localeCode) {
    final minutes = duration.inMinutes;
    if (minutes < 60) {
      return switch (localeCode) {
        'ar' => '$minutes د',
        'de' => '${minutes}m',
        _ => '${minutes}m',
      };
    }
    if (minutes < _dayMinutes) {
      final hours = (minutes / 60).round();
      return switch (localeCode) {
        'ar' => '$hours س',
        'de' => '${hours}Std',
        _ => '${hours}h',
      };
    }
    final days = (minutes / _dayMinutes).round();
    if (days >= 30) {
      final months = (days / 30).round();
      return switch (localeCode) {
        'ar' => '$months ش',
        'de' => '${months}M',
        _ => '${months}mo',
      };
    }
    return switch (localeCode) {
      'ar' => '$days ي',
      'de' => '${days}T',
      _ => '${days}d',
    };
  }
}
