import 'package:flutter_bloc/flutter_bloc.dart';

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
        if (entry.reminderEveryDays > 1 &&
            entry.reminderEveryDays != 7 &&
            entry.nextReminderAt != null) {
          var next = entry.nextReminderAt!;
          while (!next.isAfter(now)) {
            next = next.add(Duration(days: entry.reminderEveryDays));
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
        (item) => item.reminderEveryDays > 0,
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
    required int reminderEveryDays,
    required String localeCode,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return false;
    final now = DateTime.now();
    final entry = VocabEntry(
      id: now.microsecondsSinceEpoch.toString(),
      text: trimmed,
      level: level,
      kind: kind,
      sourceLanguage: sourceLanguage,
      translations: const {},
      reminderEveryDays: reminderEveryDays,
      nextReminderAt: reminderEveryDays == 0
          ? null
          : now.add(Duration(days: reminderEveryDays)),
      createdAt: now,
    );
    final entries = [entry, ...state.entries];
    try {
      await _repo.save(entries);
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
    if (reminderEveryDays > 0) {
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
    return true;
  }

  Future<void> remove(VocabEntry entry) async {
    final entries = state.entries.where((item) => item.id != entry.id).toList();
    await _reminders.cancel(entry.id);
    await _repo.save(entries);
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
      await _repo.save(entries);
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

  void selectLevel(String level) {
    emit(state.copyWith(selectedLevel: level));
  }

  @override
  Future<void> close() {
    _repo.close();
    return super.close();
  }
}
