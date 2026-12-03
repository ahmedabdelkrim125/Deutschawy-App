import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/anki_scheduler.dart';
import '../data/models/vocab_entry.dart';
import '../data/repo/study_reminder_service.dart';
import '../data/repo/vocab_repo.dart';
import 'vocab_state.dart';

class VocabCubit extends Cubit<VocabState> {
  VocabCubit(this._repo, this._reminders) : super(const VocabState());

  final VocabRepo _repo;
  final StudyReminderService _reminders;

  Future<void> load(String localeCode) async {
    emit(state.copyWith(loading: state.entries.isEmpty, clearError: true));
    try {
      final entries = await _repo.load();
      var changed = false;
      final now = DateTime.now();
      final normalized = <VocabEntry>[];
      for (final entry in entries) {
        var current = entry;
        final intervalMinutes = entry.reminderEveryMinutes;
        if (intervalMinutes > 0 &&
            intervalMinutes != 1440 &&
            intervalMinutes != 10080 &&
            entry.nextReminderAt != null) {
          var next = entry.nextReminderAt!;
          if (!next.isAfter(now)) {
            final missed =
                now.difference(next).inMinutes ~/ intervalMinutes + 1;
            next = next.add(Duration(minutes: intervalMinutes * missed));
          }
          if (next != entry.nextReminderAt) {
            current = entry.copyWith(nextReminderAt: next);
            changed = true;
          }
        }
        normalized.add(current);
      }
      if (changed) await _repo.save(normalized);
      emit(state.copyWith(loading: false, entries: normalized));
      for (final entry in normalized.where(
        (item) => item.reminderEveryMinutes > 0,
      )) {
        await _reminders.schedule(
          entry,
          localeCode: localeCode,
          requestPermission: false,
        );
      }
    } catch (error) {
      emit(state.copyWith(loading: false, error: error.toString()));
    }
  }

  Future<bool> add({
    required String text,
    required String level,
    required VocabularyKind kind,
    required VocabularyLanguage sourceLanguage,
    int reminderEveryDays = 0,
    int? reminderEveryMinutes,
    required String localeCode,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return false;
    final now = DateTime.now();
    final effectiveMinutes = reminderEveryMinutes ?? (reminderEveryDays * 1440);
    final entry = VocabEntry(
      id: now.microsecondsSinceEpoch.toString(),
      text: trimmed,
      level: level,
      kind: kind,
      sourceLanguage: sourceLanguage,
      translations: const {},
      reminderEveryMinutes: effectiveMinutes,
      nextReminderAt: effectiveMinutes <= 0
          ? null
          : now.add(Duration(minutes: effectiveMinutes)),
      createdAt: now,
    );
    final entries = [entry, ...state.entries];
    try {
      await _repo.upsertEntry(entry, entries);
    } catch (error) {
      emit(state.copyWith(error: error.toString()));
      return false;
    }
    emit(
      state.copyWith(
        entries: entries,
        clearError: true,
        reminderPermissionDenied: false,
      ),
    );
    if (effectiveMinutes > 0) {
      await _scheduleReminder(entry, localeCode: localeCode);
    }
    return true;
  }

  Future<void> updateReminder(
    VocabEntry entry,
    int reminderEveryMinutes,
    String localeCode,
  ) async {
    final now = DateTime.now();
    final updated = entry.copyWith(
      reminderEveryMinutes: reminderEveryMinutes,
      nextReminderAt: reminderEveryMinutes <= 0
          ? null
          : now.add(Duration(minutes: reminderEveryMinutes)),
      clearNextReminder: reminderEveryMinutes <= 0,
    );
    final entries = [
      for (final item in state.entries)
        if (item.id == entry.id) updated else item,
    ];
    try {
      await _repo.upsertEntry(updated, entries);
      emit(
        state.copyWith(
          entries: entries,
          clearError: true,
          reminderPermissionDenied: false,
        ),
      );
    } catch (error) {
      emit(state.copyWith(error: error.toString()));
      return;
    }

    if (reminderEveryMinutes <= 0) {
      await _reminders.cancel(entry.id);
    } else {
      await _scheduleReminder(updated, localeCode: localeCode);
    }
  }

  Future<VocabEntry> recordAnkiReview(
    VocabEntry entry,
    AnkiRating rating,
  ) async {
    final outcome = AnkiScheduler.schedule(entry, rating);
    final updated = outcome.updatedEntry;
    final entries = [
      for (final item in state.entries)
        if (item.id == entry.id) updated else item,
    ];
    await _repo.upsertEntry(updated, entries);
    emit(state.copyWith(entries: entries, clearError: true));
    return updated;
  }

  Future<void> _scheduleReminder(
    VocabEntry entry, {
    required String localeCode,
  }) async {
    try {
      final scheduled = await _reminders.schedule(
        entry,
        localeCode: localeCode,
      );
      if (!scheduled) {
        emit(
          state.copyWith(
            reminderPermissionDenied: true,
            error: 'notification_permission',
          ),
        );
      }
    } catch (error) {
      emit(state.copyWith(error: 'notification_schedule_error: $error'));
    }
  }

  Future<void> remove(VocabEntry entry) async {
    final entries = state.entries.where((item) => item.id != entry.id).toList();
    await _reminders.cancel(entry.id);
    await _repo.deleteEntry(entry.id, entries);
    emit(state.copyWith(entries: entries, clearError: true));
  }

  Future<String> translate(VocabEntry entry, VocabularyLanguage target) async {
    if (entry.sourceLanguage == target) return entry.text;
    emit(state.copyWith(busyEntryId: entry.id, clearError: true));
    try {
      final result = await _repo.translate(
        text: entry.text,
        from: entry.sourceLanguage,
        to: target,
      );
      final updated = entry.copyWith(
        translations: {...entry.translations, target.code: result},
      );
      final entries = [
        for (final item in state.entries)
          if (item.id == entry.id) updated else item,
      ];
      await _repo.upsertEntry(updated, entries);
      emit(
        state.copyWith(
          entries: entries,
          clearBusyEntry: true,
          clearError: true,
        ),
      );
      return result;
    } catch (_) {
      emit(state.copyWith(clearBusyEntry: true));
      rethrow;
    }
  }

  Future<HumanAudio?> findAudio(String text) => _repo.findHumanAudio(text);

  Future<HumanAudio?> fetchPronunciation(String text) =>
      _repo.fetchNaturalPronunciation(text);

  void selectLevel(String level) {
    emit(state.copyWith(selectedLevel: level));
  }

  @override
  Future<void> close() {
    _repo.close();
    return super.close();
  }
}
