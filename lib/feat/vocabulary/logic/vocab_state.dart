import '../data/models/vocab_entry.dart';

class VocabState {
  const VocabState({
    this.loading = true,
    this.entries = const [],
    this.selectedLevel = 'All',
    this.busyEntryId,
    this.error,
    this.reminderPermissionDenied = false,
  });

  final bool loading;
  final List<VocabEntry> entries;
  final String selectedLevel;
  final String? busyEntryId;
  final String? error;
  final bool reminderPermissionDenied;

  List<VocabEntry> get visibleEntries => selectedLevel == 'All'
      ? entries
      : entries.where((entry) => entry.level == selectedLevel).toList();

  List<VocabEntry> dueEntries([DateTime? now]) {
    final timestamp = now ?? DateTime.now();
    return entries.where((entry) => entry.isDueForReview(timestamp)).toList();
  }

  int countByMastery(VocabMastery mastery) =>
      entries.where((entry) => entry.mastery == mastery).length;

  VocabState copyWith({
    bool? loading,
    List<VocabEntry>? entries,
    String? selectedLevel,
    String? busyEntryId,
    bool clearBusyEntry = false,
    String? error,
    bool clearError = false,
    bool? reminderPermissionDenied,
  }) {
    return VocabState(
      loading: loading ?? this.loading,
      entries: entries ?? this.entries,
      selectedLevel: selectedLevel ?? this.selectedLevel,
      busyEntryId: clearBusyEntry ? null : busyEntryId ?? this.busyEntryId,
      error: clearError ? null : error ?? this.error,
      reminderPermissionDenied:
          reminderPermissionDenied ?? this.reminderPermissionDenied,
    );
  }
}
