import 'package:solar_icons/solar_icons.dart';

import '../../../core/localization/main_strings.dart';
import 'models/main_tab_model.dart';

class MainTabs {
  MainTabs._();

  static final List<MainTabModel> all = [
    MainTabModel(
      id: MainTabId.home,
      label: (strings) => strings.tabHome,
      icon: SolarIconsOutline.home,
      activeIcon: SolarIconsBold.home,
    ),
    MainTabModel(
      id: MainTabId.courses,
      label: (strings) => strings.tabCourses,
      icon: SolarIconsOutline.book,
      activeIcon: SolarIconsOutline.book,
    ),
    MainTabModel(
      id: MainTabId.words,
      label: (strings) => strings.tabWords,
      icon: SolarIconsOutline.translation,
      activeIcon: SolarIconsOutline.translation,
    ),
    MainTabModel(
      id: MainTabId.opportunities,
      label: (strings) => strings.tabOpportunities,
      icon: SolarIconsOutline.global,
      activeIcon: SolarIconsBold.earth,
    ),
    MainTabModel(
      id: MainTabId.profile,
      label: (strings) => strings.tabProfile,
      icon: SolarIconsOutline.userCircle,
      activeIcon: SolarIconsBold.userCircle,
    ),
  ];
}
