import 'package:flutter/material.dart';

import 'home_data.dart';

class BadgeModel {
  const BadgeModel({
    required this.id,
    required this.icon,
    required this.isUnlocked,
  });

  final String id;
  final IconData icon;
  final bool Function(HomeData data, DateTime now) isUnlocked;

  static final List<BadgeModel> all = [
    BadgeModel(
      id: 'starter',
      icon: Icons.flag_rounded,
      isUnlocked: (d, now) =>
          d.courses.any((course) => course.doneLectures > 0),
    ),
    BadgeModel(
      id: 'flame',
      icon: Icons.local_fire_department_rounded,
      isUnlocked: (d, now) => d.streakAt(now) >= 3,
    ),
    BadgeModel(
      id: 'falcon',
      icon: Icons.workspace_premium_rounded,
      isUnlocked: (d, now) => d.weekLectures(now) >= 5,
    ),
    BadgeModel(
      id: 'scholar',
      icon: Icons.menu_book_rounded,
      isUnlocked: (d, now) => d.savedVocabularyCount >= 10,
    ),
  ];

  static BadgeModel byId(String id) => all.firstWhere((b) => b.id == id);
}
