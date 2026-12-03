import 'package:flutter/material.dart';

import '../../../../core/localization/app_strings.dart';
import '../../../../core/widgets/coming_soon_page.dart';
import '../../data/models/main_tab_model.dart';

class MainTabPlaceholder extends StatelessWidget {
  const MainTabPlaceholder({super.key, required this.tab});

  final MainTabModel tab;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    return ComingSoonPage(
      featureTitle: tab.label(strings),
      icon: tab.activeIcon,
    );
  }
}
