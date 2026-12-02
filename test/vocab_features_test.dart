import 'dart:convert';

import 'package:deutschawy/core/localization/app_strings.dart';
import 'package:deutschawy/core/theme/app_theme.dart';
import 'package:deutschawy/core/utils/responsive_extension.dart';
import 'package:deutschawy/feat/vocabulary/data/anki_scheduler.dart';
import 'package:deutschawy/feat/vocabulary/data/models/vocab_entry.dart';
import 'package:deutschawy/feat/vocabulary/data/repo/study_reminder_service.dart';
import 'package:deutschawy/feat/vocabulary/data/repo/vocab_repo.dart';
import 'package:deutschawy/feat/vocabulary/data/vocab_answer_checker.dart';
import 'package:deutschawy/feat/vocabulary/logic/vocab_cubit.dart';
import 'package:deutschawy/feat/vocabulary/ui/vocabulary_screen.dart';
import 'package:deutschawy/feat/vocabulary/ui/widgets/reminder_picker_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('VocabEntry custom reminder intervals', () {
    test('supports custom minutes, hours, and days with JSON round-trip', () {
      final threeMin = VocabEntry(
        id: '1',
        text: 'Hallo',
        level: 'A1',
        kind: VocabularyKind.word,
        sourceLanguage: VocabularyLanguage.german,
        translations: const {'ar': 'مرحبا'},
        reminderEveryMinutes: 3,
        nextReminderAt: DateTime(2026, 12, 2, 12, 3),
        createdAt: DateTime(2026, 12, 2, 12, 0),
      );

      final twoDays = VocabEntry(
        id: '2',
        text: 'das Buch',
        level: 'A1',
        kind: VocabularyKind.word,
        sourceLanguage: VocabularyLanguage.german,
        translations: const {'ar': 'الكتاب'},
        reminderEveryDays: 2,
        nextReminderAt: DateTime(2026, 12, 4),
        createdAt: DateTime(2026, 12, 2),
      );

      final restoredMin = VocabEntry.fromJson(threeMin.toJson());
      final restoredDays = VocabEntry.fromJson(twoDays.toJson());

      expect(restoredMin.reminderEveryMinutes, 3);
      expect(restoredDays.reminderEveryMinutes, 2880);
      expect(restoredDays.reminderEveryDays, 2);
    });
  });

  group('AnkiScheduler', () {
    final baseEntry = VocabEntry(
      id: 'anki-1',
      text: 'der Bahnhof',
      level: 'A1',
      kind: VocabularyKind.word,
      sourceLanguage: VocabularyLanguage.german,
      translations: const {'ar': 'محطة القطار'},
      reminderEveryMinutes: 0,
      nextReminderAt: null,
      createdAt: DateTime(2026, 12, 1),
    );

    test('progresses intervals across Good ratings and reaches mastered', () {
      final t0 = DateTime(2026, 12, 2, 10, 0);
      final first = AnkiScheduler.schedule(baseEntry, AnkiRating.good, now: t0);
      expect(first.interval.inDays, 1);
      expect(first.updatedEntry.srsRepetitions, 1);
      expect(first.updatedEntry.correctStreak, 1);

      final second = AnkiScheduler.schedule(
        first.updatedEntry,
        AnkiRating.good,
        now: t0.add(const Duration(days: 1)),
      );
      expect(second.interval.inDays, 3);
      expect(second.updatedEntry.srsRepetitions, 2);

      final third = AnkiScheduler.schedule(
        second.updatedEntry,
        AnkiRating.good,
        now: t0.add(const Duration(days: 4)),
      );
      expect(third.interval.inDays, greaterThanOrEqualTo(7));
      expect(third.updatedEntry.srsRepetitions, 3);
      expect(third.updatedEntry.mastery, VocabMastery.mastered);
    });

    test('Again rating resets repetitions, increments lapses, and sets short step', () {
      final learned = AnkiScheduler.schedule(baseEntry, AnkiRating.easy).updatedEntry;
      final lapsed = AnkiScheduler.schedule(learned, AnkiRating.again);

      expect(lapsed.interval.inMinutes, 10);
      expect(lapsed.updatedEntry.srsRepetitions, 0);
      expect(lapsed.updatedEntry.srsLapses, 1);
      expect(lapsed.updatedEntry.correctStreak, 0);
    });
  });

  group('VocabAnswerChecker', () {
    test('marks exact match as correct', () {
      final res = VocabAnswerChecker.check(
        expected: 'das Haus',
        userInput: '  das   Haus ',
      );
      expect(res.isCorrect, isTrue);
      expect(res.mistakes, isEmpty);
    });

    test('detects wrong German article', () {
      final res = VocabAnswerChecker.check(
        expected: 'das Buch',
        userInput: 'die Buch',
      );
      expect(res.isCorrect, isFalse);
      expect(
        res.mistakes.any((m) => m.type == MistakeIssueType.wrongArticle),
        isTrue,
      );
    });

    test('detects missing German article', () {
      final res = VocabAnswerChecker.check(
        expected: 'der Tisch',
        userInput: 'Tisch',
      );
      expect(res.isCorrect, isFalse);
      expect(
        res.mistakes.any((m) => m.type == MistakeIssueType.missingArticle),
        isTrue,
      );
    });

    test('detects capitalization-only error', () {
      final res = VocabAnswerChecker.check(
        expected: 'Haus',
        userInput: 'haus',
      );
      expect(res.isCorrect, isFalse);
      expect(
        res.mistakes.any((m) => m.type == MistakeIssueType.capitalization),
        isTrue,
      );
    });

    test('detects umlaut/ß omission', () {
      final res = VocabAnswerChecker.check(
        expected: 'schön',
        userInput: 'schon',
      );
      expect(res.isCorrect, isFalse);
      expect(
        res.mistakes.any((m) => m.type == MistakeIssueType.umlautOrEszett),
        isTrue,
      );
    });

    test('reports word mismatch and character diff for phrases', () {
      final res = VocabAnswerChecker.check(
        expected: 'Guten Morgen',
        userInput: 'Gutten Morgn',
      );
      expect(res.isCorrect, isFalse);
      expect(
        res.mistakes.any((m) => m.type == MistakeIssueType.wordMismatch),
        isTrue,
      );
      expect(
        res.expectedDiff.any((d) => d.kind == DiffKind.missing),
        isTrue,
      );
      expect(
        res.actualDiff.any((d) => d.kind == DiffKind.extra),
        isTrue,
      );
    });
  });

  group('VocabRepo natural pronunciation', () {
    test('falls back to cloud neural TTS audio when Wiktionary has no recording', () async {
      SharedPreferences.setMockInitialValues({});
      final repo = VocabRepo(
        client: MockClient((request) async {
          if (request.url.host == 'de.wiktionary.org' ||
              request.url.host == 'en.wiktionary.org' ||
              request.url.host == 'commons.wikimedia.org') {
            return http.Response(
              jsonEncode({'query': {'pages': {'-1': {'missing': ''}}}}),
              200,
              headers: {'content-type': 'application/json'},
            );
          }
          if (request.url.host == 'translate.googleapis.com') {
            return http.Response.bytes(
              [73, 68, 51, 3, 0],
              200,
              headers: {'content-type': 'audio/mpeg'},
            );
          }
          throw StateError('Unexpected URL: ${request.url}');
        }),
      );

      final audio = await repo.fetchNaturalPronunciation('Ich möchte Kaffee');
      expect(audio, isNotNull);
      expect(audio!.mimeType, 'audio/mpeg');
      expect(audio.bytes, [73, 68, 51, 3, 0]);
      repo.close();
    });
  });

  group('VocabularyScreen UI', () {
    testWidgets('shows Arabic "نطق" label, Anki hub, and single-word test flow', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final cubit = _MockVocabCubit([
        VocabEntry(
          id: 'w1',
          text: 'das Buch',
          level: 'A1',
          kind: VocabularyKind.word,
          sourceLanguage: VocabularyLanguage.german,
          translations: const {'ar': 'الكتاب'},
          reminderEveryMinutes: 3,
          nextReminderAt: DateTime.now().add(const Duration(minutes: 3)),
          createdAt: DateTime.now(),
        ),
      ]);

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('ar'),
          supportedLocales: AppStrings.supportedLocales,
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: AppTheme.light,
          home: BlocProvider<VocabCubit>.value(
            value: cubit,
            child: const ResponsiveInit(child: VocabularyScreen()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Label changed from "استمع للنطق البشري" to "نطق"
      expect(find.text('نطق'), findsOneWidget);
      expect(find.text('استمع للنطق البشري'), findsNothing);

      // Custom 3-minute reminder badge displayed
      expect(find.text('كل 3 دقائق'), findsOneWidget);

      // Anki & Test buttons present
      expect(find.textContaining('مراجعة Anki'), findsOneWidget);
      expect(find.text('اختبر نفسك'), findsOneWidget);
      expect(find.text('اختبار'), findsOneWidget);

      // Open single-word quiz and submit a wrong answer with article mistake
      await tester.tap(find.text('اختبار'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).last, 'die Buch');
      await tester.tap(find.text('تحقق من الإجابة'));
      await tester.pumpAndSettle();

      expect(find.textContaining('غلط في أداة التعريف'), findsOneWidget);

      // Retry with exact answer -> shows animated success card
      await tester.tap(find.text('حاول تاني'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).last, 'das Buch');
      await tester.tap(find.text('تحقق من الإجابة'));
      await tester.pumpAndSettle();

      expect(find.text('إجابة صحيحة! ممتاز'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await cubit.close();
    });

    testWidgets('ReminderSelector lets user enter custom minutes', (tester) async {
      int selected = 0;
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('ar'),
          supportedLocales: AppStrings.supportedLocales,
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: AppTheme.light,
          home: Scaffold(
            body: ResponsiveInit(
              child: ReminderSelector(
                initialMinutes: 0,
                onChanged: (value) => selected = value,
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('كل 10 دقائق'));
      await tester.pump();
      expect(selected, 10);

      await tester.tap(find.text('مخصص'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '25');
      await tester.pump();
      expect(selected, 25);
    });
  });
}

class _MockVocabCubit extends VocabCubit {
  _MockVocabCubit(List<VocabEntry> entries)
    : super(VocabRepo(), StudyReminderService.instance) {
    emit(state.copyWith(loading: false, entries: entries));
  }

  @override
  Future<VocabEntry> recordAnkiReview(
    VocabEntry entry,
    AnkiRating rating,
  ) async {
    final updated = AnkiScheduler.schedule(entry, rating).updatedEntry;
    final entries = [
      for (final item in state.entries)
        if (item.id == entry.id) updated else item,
    ];
    emit(state.copyWith(entries: entries));
    return updated;
  }
}
