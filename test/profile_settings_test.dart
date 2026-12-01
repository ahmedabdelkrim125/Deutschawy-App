import 'package:deutschawy/core/localization/app_strings.dart';
import 'package:deutschawy/core/localization/locale_cubit.dart';
import 'package:deutschawy/core/theme/app_theme.dart';
import 'package:deutschawy/core/theme/theme_cubit.dart';
import 'package:deutschawy/core/utils/responsive_extension.dart';
import 'package:deutschawy/feat/courses/data/repo/courses_repo.dart';
import 'package:deutschawy/feat/courses/logic/courses_cubit.dart';
import 'package:deutschawy/feat/home/data/repo/home_repo.dart';
import 'package:deutschawy/feat/home/logic/home_cubit.dart';
import 'package:deutschawy/feat/profile/ui/profile_screen.dart';
import 'package:deutschawy/feat/vocabulary/data/repo/study_reminder_service.dart';
import 'package:deutschawy/feat/vocabulary/data/repo/vocab_repo.dart';
import 'package:deutschawy/feat/vocabulary/logic/vocab_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('profile settings persist theme and language choices', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final themeCubit = ThemeCubit(preferences);
    final localeCubit = LocaleCubit(preferences);
    final homeCubit = HomeCubit(HomeRepo());
    final coursesCubit = CoursesCubit(CoursesRepo(), homeCubit);
    final vocabCubit = VocabCubit(VocabRepo(), StudyReminderService.instance);

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: themeCubit),
          BlocProvider.value(value: localeCubit),
          BlocProvider.value(value: homeCubit),
          BlocProvider.value(value: coursesCubit),
          BlocProvider.value(value: vocabCubit),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          supportedLocales: AppStrings.supportedLocales,
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: AppTheme.light,
          home: const ResponsiveInit(child: ProfileScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Your profile'), findsOneWidget);

    final scrollable = find.descendant(
      of: find.byType(ListView),
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(
      find.text('Dark'),
      300,
      scrollable: scrollable,
    );
    await themeCubit.setMode(ThemeMode.dark);
    final restoredThemeCubit = ThemeCubit(preferences);
    expect(themeCubit.state, ThemeMode.dark);
    await tester.pumpAndSettle();
    expect(themeCubit.state, ThemeMode.dark);
    expect(restoredThemeCubit.state, ThemeMode.dark);
    expect(
      tester
          .widget<ChoiceChip>(
            find.ancestor(
              of: find.text('Dark'),
              matching: find.byType(ChoiceChip),
            ),
          )
          .selected,
      isTrue,
    );

    await tester.scrollUntilVisible(
      find.text('Deutsch'),
      300,
      scrollable: scrollable,
    );
    await localeCubit.setLanguage('de');
    final restoredLocaleCubit = LocaleCubit(preferences);
    await tester.pumpAndSettle();
    expect(localeCubit.state.languageCode, 'de');
    expect(restoredLocaleCubit.state.languageCode, 'de');
    expect(
      tester
          .widget<ChoiceChip>(
            find.ancestor(
              of: find.text('Deutsch'),
              matching: find.byType(ChoiceChip),
            ),
          )
          .selected,
      isTrue,
    );

    await tester.pumpWidget(const SizedBox.shrink());
    await vocabCubit.close();
    await coursesCubit.close();
    await homeCubit.close();
    await localeCubit.close();
    await themeCubit.close();
    await restoredLocaleCubit.close();
    await restoredThemeCubit.close();
  });
}
