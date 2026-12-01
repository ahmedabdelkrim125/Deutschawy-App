import 'package:flutter/widgets.dart';

import '../../../../core/localization/app_strings.dart';

enum MainTabId { home, courses, words, opportunities, profile }

class MainTabModel {
  const MainTabModel({
    required this.id,
    required this.label,
    required this.icon,
    required this.activeIcon,
  });

  final MainTabId id;
  final String Function(AppStrings strings) label;
  final IconData icon;
  final IconData activeIcon;
}
