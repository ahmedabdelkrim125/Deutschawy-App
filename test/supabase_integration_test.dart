import 'package:deutschawy/core/localization/app_strings.dart';
import 'package:deutschawy/core/localization/locale_cubit.dart';
import 'package:deutschawy/core/supabase/supabase_config.dart';
import 'package:deutschawy/core/supabase/supabase_service.dart';
import 'package:deutschawy/core/theme/app_theme.dart';
import 'package:deutschawy/core/theme/theme_cubit.dart';
import 'package:deutschawy/core/utils/responsive_extension.dart';
import 'package:deutschawy/feat/auth/data/auth_service.dart';
import 'package:deutschawy/feat/auth/ui/otp_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('SupabaseConfig points to Deutschawy App project with publishable key', () {
    expect(SupabaseConfig.url, 'https://igubjjprwhtbprhmjrhg.supabase.co');
    expect(SupabaseConfig.publishableKey, startsWith('sb_publishable_'));
    expect(
      SupabaseConfig.authRedirectUrl,
      'io.deutschawy.app://login-callback/',
    );
  });

  test(
    'SupabaseService gracefully reports uninitialized state in unit tests',
    () {
      final service = SupabaseService.instance;
      expect(service.isInitialized, isFalse);
      expect(service.client, isNull);
      expect(service.currentUser, isNull);
      expect(service.currentSession, isNull);
      expect(service.isAuthenticated, isFalse);
      expect(service.scopedStorageKey('home_data_v1'), 'home_data_v1');
    },
  );

  testWidgets('OtpScreen renders 6-digit OTP boxes and verify button', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final localeCubit = LocaleCubit(prefs);
    final themeCubit = ThemeCubit(prefs);

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: localeCubit),
          BlocProvider.value(value: themeCubit),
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
          home: const ResponsiveInit(
            child: OtpScreen(
              email: 'learner@deutschawy.app',
              fullName: 'Ahmed',
              mode: OtpVerificationMode.signup,
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Verify your account'), findsOneWidget);
    expect(find.text('learner@deutschawy.app'), findsOneWidget);
    expect(find.text('Verify'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '123456');
    await tester.pump();
    expect(find.text('1'), findsOneWidget);
    expect(find.text('6'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await localeCubit.close();
    await themeCubit.close();
  });
}
