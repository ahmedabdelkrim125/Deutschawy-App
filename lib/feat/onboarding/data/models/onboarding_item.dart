import '../../../../core/localization/app_strings.dart';

class OnboardingItem {
  const OnboardingItem({
    required this.image,
    required this.title,
    required this.subtitle,
  });

  final String image;
  final String Function(AppStrings strings) title;
  final String Function(AppStrings strings) subtitle;
}
