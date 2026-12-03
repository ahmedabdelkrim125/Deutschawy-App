import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/localization/app_strings.dart';
import 'core/localization/locale_cubit.dart';
import 'core/routes/app_router.dart';
import 'core/routes/app_routes.dart';
import 'core/storage/app_prefs.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_cubit.dart';
import 'core/utils/responsive_extension.dart';

class DeutschawyApp extends StatelessWidget {
  const DeutschawyApp({super.key, required this.prefs});

  final SharedPreferences prefs;

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<AppPrefs>(
      create: (_) => AppPrefs(prefs),
      child: MultiBlocProvider(
        providers: [
          BlocProvider<LocaleCubit>(create: (_) => LocaleCubit(prefs)),
          BlocProvider<ThemeCubit>(create: (_) => ThemeCubit(prefs)),
        ],
        child: BlocBuilder<LocaleCubit, Locale>(
          builder: (context, locale) {
            return BlocBuilder<ThemeCubit, ThemeMode>(
              builder: (context, themeMode) {
                return MaterialApp(
                  title: 'Deutschawy',
                  debugShowCheckedModeBanner: false,
                  locale: locale,
                  supportedLocales: AppStrings.supportedLocales,
                  localizationsDelegates: const [
                    GlobalMaterialLocalizations.delegate,
                    GlobalWidgetsLocalizations.delegate,
                    GlobalCupertinoLocalizations.delegate,
                  ],
                  theme: AppTheme.light,
                  darkTheme: AppTheme.dark,
                  themeMode: themeMode,
                  builder: (context, child) {
                    final isDark =
                        Theme.of(context).brightness == Brightness.dark;
                    final overlay = isDark
                        ? SystemUiOverlayStyle.light
                        : SystemUiOverlayStyle.dark;
                    return GestureDetector(
                      behavior: HitTestBehavior.translucent,
                      onTap: () =>
                          FocusManager.instance.primaryFocus?.unfocus(),
                      child: AnnotatedRegion<SystemUiOverlayStyle>(
                        value: overlay.copyWith(
                          statusBarColor: Colors.transparent,
                        ),
                        child: ResponsiveInit(
                          child: child ?? const SizedBox.shrink(),
                        ),
                      ),
                    );
                  },
                  initialRoute: AppRoutes.splash,
                  onGenerateRoute: AppRouter.onGenerateRoute,
                );
              },
            );
          },
        ),
      ),
    );
  }
}
