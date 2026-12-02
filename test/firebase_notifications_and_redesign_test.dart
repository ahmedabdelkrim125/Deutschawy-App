import 'package:deutschawy/core/localization/app_strings.dart';
import 'package:deutschawy/core/localization/locale_cubit.dart';
import 'package:deutschawy/core/notifications/app_notification_item.dart';
import 'package:deutschawy/core/notifications/firebase_notification_service.dart';
import 'package:deutschawy/core/theme/app_theme.dart';
import 'package:deutschawy/core/theme/theme_cubit.dart';
import 'package:deutschawy/core/utils/responsive_extension.dart';
import 'package:deutschawy/feat/courses/data/repo/courses_repo.dart';
import 'package:deutschawy/feat/courses/logic/courses_cubit.dart';
import 'package:deutschawy/feat/home/data/repo/home_repo.dart';
import 'package:deutschawy/feat/home/logic/home_cubit.dart';
import 'package:deutschawy/feat/home/ui/home_screen.dart';
import 'package:deutschawy/feat/notifications/ui/notifications_screen.dart';
import 'package:deutschawy/feat/vocabulary/data/repo/study_reminder_service.dart';
import 'package:deutschawy/feat/vocabulary/data/repo/vocab_repo.dart';
import 'package:deutschawy/feat/vocabulary/logic/vocab_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('AppNotificationItem serializes and deserializes cleanly', () {
    final item = AppNotificationItem(
      id: 'n1',
      title: 'Neues Update',
      body: 'Neue Lektionen verfügbar',
      receivedAt: DateTime(2026, 12, 2, 17, 0),
      source: 'announcement',
      read: false,
      route: '/words',
    );

    final restored = AppNotificationItem.fromJson(item.toJson());
    expect(restored.id, 'n1');
    expect(restored.title, 'Neues Update');
    expect(restored.source, 'announcement');
    expect(restored.read, isFalse);
    expect(restored.copyWith(read: true).read, isTrue);
  });

  test('FirebaseNotificationService persists offline inbox items and read state', () async {
    SharedPreferences.setMockInitialValues({});
    final service = FirebaseNotificationService.instance;
    await service.clearInbox();

    await service.addLocalInboxNotification(
      AppNotificationItem(
        id: 'push-1',
        title: 'أهلاً بك في دويتشاوي',
        body: 'تم تفعيل الإشعارات',
        receivedAt: DateTime(2026, 12, 2, 17, 5),
        source: 'firebase',
      ),
    );
    expect(service.currentInbox.length, 1);
    expect(service.currentInbox.first.read, isFalse);

    await service.markAllRead();
    expect(service.currentInbox.first.read, isTrue);

    await service.clearInbox();
    expect(service.currentInbox, isEmpty);
  });

  testWidgets('Redesigned HomeScreen renders hero goal card and quick hub cleanly', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final homeCubit = HomeCubit(HomeRepo())..load();
    final coursesCubit = CoursesCubit(CoursesRepo(), homeCubit);
    final vocabCubit = VocabCubit(VocabRepo(), StudyReminderService.instance);
    final themeCubit = ThemeCubit(prefs);
    final localeCubit = LocaleCubit(prefs);

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: homeCubit),
          BlocProvider.value(value: coursesCubit),
          BlocProvider.value(value: vocabCubit),
          BlocProvider.value(value: themeCubit),
          BlocProvider.value(value: localeCubit),
        ],
        child: MaterialApp(
          locale: const Locale('ar'),
          supportedLocales: AppStrings.supportedLocales,
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: AppTheme.light,
          home: ResponsiveInit(
            child: HomeScreen(onOpenCourses: () {}, onOpenWords: () {}),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('هدف اليوم'), findsOneWidget);
    expect(find.text('مراجعة Anki'), findsOneWidget);
    expect(find.text('نشاط الأسبوع'), findsOneWidget);
    expect(find.byTooltip('الإشعارات'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await homeCubit.close();
    await coursesCubit.close();
    await vocabCubit.close();
    await themeCubit.close();
    await localeCubit.close();
  });

  testWidgets('NotificationsScreen renders Firebase/offline inbox items', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final service = FirebaseNotificationService.instance;
    await service.clearInbox();
    await service.addLocalInboxNotification(
      AppNotificationItem(
        id: 'test-push-1',
        title: 'تحديث جديد',
        body: 'راجع كلماتك اليوم',
        receivedAt: DateTime(2026, 12, 2, 17, 10),
        source: 'firebase',
      ),
    );

    final vocabCubit = VocabCubit(VocabRepo(), StudyReminderService.instance);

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
          value: vocabCubit,
          child: ResponsiveInit(child: NotificationsScreen(onOpenWords: () {})),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('تحديث جديد'), findsOneWidget);
    expect(find.text('راجع كلماتك اليوم'), findsOneWidget);

    await service.clearInbox();
    await tester.pumpWidget(const SizedBox.shrink());
    await vocabCubit.close();
  });
}
