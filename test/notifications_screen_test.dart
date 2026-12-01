import 'package:deutschawy/core/utils/responsive_extension.dart';
import 'package:deutschawy/core/theme/app_theme.dart';
import 'package:deutschawy/feat/main/ui/main_screen.dart';
import 'package:deutschawy/feat/notifications/ui/notifications_screen.dart';
import 'package:deutschawy/feat/vocabulary/data/models/vocab_entry.dart';
import 'package:deutschawy/feat/vocabulary/data/repo/study_reminder_service.dart';
import 'package:deutschawy/feat/vocabulary/data/repo/vocab_repo.dart';
import 'package:deutschawy/feat/vocabulary/logic/vocab_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('notifications page lists saved vocabulary reminders', (
    tester,
  ) async {
    final cubit = _TestVocabCubit([
      VocabEntry(
        id: 'guten-tag',
        text: 'Guten Tag',
        level: 'A1',
        kind: VocabularyKind.dailyPhrase,
        sourceLanguage: VocabularyLanguage.german,
        translations: const {},
        reminderEveryDays: 2,
        nextReminderAt: DateTime.now().add(const Duration(days: 2)),
        createdAt: DateTime.now(),
      ),
    ]);

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        theme: AppTheme.light,
        home: BlocProvider<VocabCubit>.value(
          value: cubit,
          child: ResponsiveInit(child: NotificationsScreen(onOpenWords: () {})),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Notifications'), findsOneWidget);
    expect(find.text('Guten Tag'), findsOneWidget);
    expect(find.text('Every 2 days'), findsOneWidget);
    expect(find.text('No reminders yet'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await cubit.close();
  });

  testWidgets('home notification bell opens the page with its Cubit', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        theme: AppTheme.light,
        home: const ResponsiveInit(child: MainScreen()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Notifications'));
    await tester.pumpAndSettle();

    expect(find.text('Notifications'), findsOneWidget);
    expect(find.text('No reminders yet'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
  });
}

class _TestVocabCubit extends VocabCubit {
  _TestVocabCubit(List<VocabEntry> entries)
    : super(VocabRepo(), StudyReminderService.instance) {
    emit(state.copyWith(loading: false, entries: entries));
  }
}
