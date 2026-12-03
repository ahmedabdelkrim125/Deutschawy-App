import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/const/app_text_styles.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/localization/locale_cubit.dart';
import '../../../core/localization/main_strings.dart';
import '../../../core/notifications/firebase_notification_service.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/supabase/supabase_service.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/theme_cubit.dart';
import '../../../core/widgets/coming_soon_page.dart';
import '../../courses/data/repo/course_reminder_service.dart';
import '../../courses/data/repo/courses_repo.dart';
import '../../courses/logic/courses_cubit.dart';
import '../../courses/ui/courses_screen.dart';
import '../../home/data/repo/home_repo.dart';
import '../../home/logic/home_cubit.dart';
import '../../home/ui/home_screen.dart';
import '../../profile/ui/profile_screen.dart';
import '../../vocabulary/data/repo/study_reminder_service.dart';
import '../../vocabulary/data/repo/vocab_repo.dart';
import '../../vocabulary/logic/vocab_cubit.dart';
import '../../vocabulary/logic/vocab_state.dart';
import '../../vocabulary/ui/vocabulary_screen.dart';
import '../data/main_tabs.dart';
import '../data/models/main_tab_model.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  final List<MainTabModel> _tabs = MainTabs.all;
  final Set<int> _visited = {0};
  int _index = 0;
  StreamSubscription<AuthState>? _authSub;

  @override
  void initState() {
    super.initState();
    _authSub = SupabaseService.instance.onAuthStateChange?.listen((event) {
      if (!mounted) return;
      if (event.event == AuthChangeEvent.signedOut) {
        Navigator.of(
          context,
        ).pushNamedAndRemoveUntil(AppRoutes.auth, (route) => false);
      }
    });
    unawaited(_syncProfilePreferences());
  }

  Future<void> _syncProfilePreferences() async {
    final client = SupabaseService.instance.client;
    final userId = SupabaseService.instance.currentUserId;
    if (client == null || userId == null) return;
    try {
      final profile = await client
          .from('profiles')
          .select('preferred_locale, theme_mode')
          .eq('id', userId)
          .maybeSingle()
          .timeout(const Duration(seconds: 8));
      if (!mounted || profile == null) return;
      await context.read<ThemeCubit>().syncFromProfile(
        profile['theme_mode'] as String?,
      );
      if (!mounted) return;
      await context.read<LocaleCubit>().syncFromProfile(
        profile['preferred_locale'] as String?,
      );
      unawaited(
        FirebaseNotificationService.instance.syncAnnouncementsFromSupabase(),
      );
      if (mounted) {
        unawaited(
          CourseReminderService.instance.rescheduleActive(
            localeCode: context.read<LocaleCubit>().state.languageCode,
          ),
        );
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }

  int _indexFor(MainTabId id) => _tabs.indexWhere((tab) => tab.id == id);

  void _select(int value) {
    if (value == _index) return;
    HapticFeedback.selectionClick();
    setState(() {
      _index = value;
      _visited.add(value);
    });
  }

  Widget _pageFor(MainTabModel tab, AppStrings strings) {
    return switch (tab.id) {
      MainTabId.home => HomeScreen(
        onOpenCourses: () => _select(_indexFor(MainTabId.courses)),
        onOpenWords: () => _select(_indexFor(MainTabId.words)),
      ),
      MainTabId.courses => const CoursesScreen(),
      MainTabId.opportunities => ComingSoonPage(
        featureTitle: strings.tabOpportunities,
        icon: tab.activeIcon,
        description: strings.comingSoonOpportunitiesDesc,
        highlights: [
          strings.kindAusbildung,
          strings.kindRemote,
          strings.fieldGerman,
        ],
        onAction: () => _select(_indexFor(MainTabId.home)),
      ),
      MainTabId.words => const VocabularyScreen(),
      MainTabId.profile => const ProfileScreen(),
    };
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = context.strings;
    final localeCode = strings.code;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return MultiBlocProvider(
      providers: [
        BlocProvider<HomeCubit>(create: (_) => HomeCubit(HomeRepo())..load()),
        BlocProvider<CoursesCubit>(
          create: (context) =>
              CoursesCubit(CoursesRepo(), context.read<HomeCubit>())..load(),
        ),
        BlocProvider<VocabCubit>(
          create: (context) =>
              VocabCubit(VocabRepo(), StudyReminderService.instance)
                ..load(localeCode),
        ),
      ],
      child: BlocListener<VocabCubit, VocabState>(
        listenWhen: (previous, current) =>
            previous.entries.length != current.entries.length ||
            (previous.loading && !current.loading),
        listener: (context, state) {
          context.read<HomeCubit>().syncSavedVocabularyCount(
            state.entries.length,
          );
        },
        child: PopScope(
          canPop: _index == 0,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && _index != 0) {
              _select(0);
            }
          },
          child: Material(
            type: MaterialType.transparency,
            child: GlassScaffold(
            background: ColoredBox(color: palette.background),
            backgroundColor: palette.background,
            statusBarStyle: GlassStatusBarStyle.auto,
            body: Stack(
              children: [
                for (var i = 0; i < _tabs.length; i++)
                  if (_visited.contains(i))
                    Positioned.fill(
                      key: ValueKey(_tabs[i].id),
                      child: _MainPage(
                        selected: i == _index,
                        child: _pageFor(_tabs[i], strings),
                      ),
                    ),
              ],
            ),
            bottomBar: GlassTabBar.bottom(
              selectedIndex: _index,
              onTabSelected: _select,
              settings: isDark
                  ? LiquidGlassSettings.ios27Dark
                  : LiquidGlassSettings.ios27Light,
              indicatorColor: palette.accent.withValues(
                alpha: isDark ? 0.30 : 0.16,
              ),
              selectedIconColor: palette.accent,
              selectedLabelColor: palette.accent,
              unselectedIconColor: palette.text,
              unselectedLabelColor: palette.text,
              textStyle: const TextStyle(
                fontFamily: AppTextStyles.font,
                fontSize: 11,
                height: 1.2,
                fontWeight: FontWeight.w500,
                decoration: TextDecoration.none,
              ),
              tabs: [
                for (final tab in _tabs)
                  GlassTab(
                    icon: Icon(tab.icon),
                    activeIcon: Icon(tab.activeIcon),
                    label: tab.label(strings),
                  ),
              ],
            ),
          ),
        ),
      ),
      ),
    );
  }
}

class _MainPage extends StatelessWidget {
  const _MainPage({required this.selected, required this.child});

  final bool selected;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: selected ? 1 : 0,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
      child: TickerMode(
        enabled: selected,
        child: IgnorePointer(ignoring: !selected, child: child),
      ),
    );
  }
}
