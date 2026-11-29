import '../../../../core/const/app_images.dart';
import '../models/onboarding_item.dart';

class OnboardingRepo {
  const OnboardingRepo();

  static final List<OnboardingItem> _items = [
    OnboardingItem(
      image: AppImages.onboarding1,
      title: (strings) => strings.onboarding1Title,
      subtitle: (strings) => strings.onboarding1Subtitle,
    ),
    OnboardingItem(
      image: AppImages.onboarding2,
      title: (strings) => strings.onboarding2Title,
      subtitle: (strings) => strings.onboarding2Subtitle,
    ),
    OnboardingItem(
      image: AppImages.onboarding3,
      title: (strings) => strings.onboarding3Title,
      subtitle: (strings) => strings.onboarding3Subtitle,
    ),
  ];

  List<OnboardingItem> get items => _items;
}
