import 'package:flutter/widgets.dart';

class AppStrings {
  const AppStrings(this.code);

  final String code;

  static const List<String> codes = ['ar', 'en', 'de'];

  static const List<Locale> supportedLocales = [
    Locale('ar'),
    Locale('en'),
    Locale('de'),
  ];

  static AppStrings of(BuildContext context) {
    return AppStrings(Localizations.localeOf(context).languageCode);
  }

  static String languageName(String code) {
    return switch (code) {
      'ar' => 'العربية',
      'de' => 'Deutsch',
      _ => 'English',
    };
  }

  String _t(String key) => _values[code]?[key] ?? _values['en']![key]!;

  String get appNamePrefix => _t('appNamePrefix');
  String get appNameAccent => _t('appNameAccent');

  String get onboarding1Title => _t('onboarding1Title');
  String get onboarding1Subtitle => _t('onboarding1Subtitle');
  String get onboarding2Title => _t('onboarding2Title');
  String get onboarding2Subtitle => _t('onboarding2Subtitle');
  String get onboarding3Title => _t('onboarding3Title');
  String get onboarding3Subtitle => _t('onboarding3Subtitle');

  String get next => _t('next');
  String get skip => _t('skip');
  String get getStarted => _t('getStarted');
  String get language => _t('language');

  String get authTitle => _t('authTitle');
  String get authSubtitle => _t('authSubtitle');
  String get login => _t('login');
  String get createAccount => _t('createAccount');

  String get homeTitle => _t('homeTitle');
  String get homeWelcome => _t('homeWelcome');

  static const Map<String, Map<String, String>> _values = {
    'ar': {
      'appNamePrefix': 'دويتش',
      'appNameAccent': 'اوي',
      'onboarding1Title': 'اتعلم ألماني بطريقتك',
      'onboarding1Subtitle':
          'ضيف كل كورساتك في مكان واحد، وشوف وصلت لفين وفاضل كام ساعة.',
      'onboarding2Title': 'كلمات بتفضل في دماغك',
      'onboarding2Subtitle':
          'احفظ الكلمات والجمل بالصوت والصور، وهنفكرك بيها في الوقت المناسب.',
      'onboarding3Title': 'كل إنجاز ليه لقب',
      'onboarding3Subtitle':
          'حافظ على أيامك المتتالية واكسب ألقاب وشارات كل ما تتقدم.',
      'next': 'التالي',
      'skip': 'تخطي',
      'getStarted': 'يلا نبدأ',
      'language': 'اللغة',
      'authTitle': 'أهلا بيك في دويتشاوي',
      'authSubtitle':
          'سجّل دخولك أو اعمل حساب جديد وكمّل رحلتك في تعلم الألماني.',
      'login': 'تسجيل الدخول',
      'createAccount': 'إنشاء حساب',
      'homeTitle': 'الرئيسية',
      'homeWelcome': 'أهلا بيك في دويتشاوي، هنجهز كورساتك هنا قريب.',
    },
    'en': {
      'appNamePrefix': 'Deutsch',
      'appNameAccent': 'awy',
      'onboarding1Title': 'Learn German your way',
      'onboarding1Subtitle':
          'Keep all your courses in one place and see how far you have come and how many hours are left.',
      'onboarding2Title': 'Words that stick',
      'onboarding2Subtitle':
          'Save words and phrases with audio and images, and get reminded at just the right time.',
      'onboarding3Title': 'Every win earns a title',
      'onboarding3Subtitle':
          'Keep your streak alive and unlock titles and badges as you progress.',
      'next': 'Next',
      'skip': 'Skip',
      'getStarted': 'Get started',
      'language': 'Language',
      'authTitle': 'Welcome to Deutschawy',
      'authSubtitle':
          'Log in or create an account to continue your German journey.',
      'login': 'Log in',
      'createAccount': 'Create account',
      'homeTitle': 'Home',
      'homeWelcome':
          'Welcome to Deutschawy. Your courses will be set up here soon.',
    },
    'de': {
      'appNamePrefix': 'Deutsch',
      'appNameAccent': 'awy',
      'onboarding1Title': 'Lerne Deutsch auf deine Art',
      'onboarding1Subtitle':
          'Alle deine Kurse an einem Ort. Sieh, wie weit du bist und wie viele Stunden noch fehlen.',
      'onboarding2Title': 'Wörter, die hängen bleiben',
      'onboarding2Subtitle':
          'Speichere Wörter und Sätze mit Audio und Bildern und werde im richtigen Moment erinnert.',
      'onboarding3Title': 'Jeder Erfolg verdient einen Titel',
      'onboarding3Subtitle':
          'Halte deine Serie am Leben und schalte Titel und Abzeichen frei.',
      'next': 'Weiter',
      'skip': 'Überspringen',
      'getStarted': "Los geht's",
      'language': 'Sprache',
      'authTitle': 'Willkommen bei Deutschawy',
      'authSubtitle':
          'Melde dich an oder erstelle ein Konto, um deine Deutsch-Reise fortzusetzen.',
      'login': 'Anmelden',
      'createAccount': 'Konto erstellen',
      'homeTitle': 'Start',
      'homeWelcome':
          'Willkommen bei Deutschawy. Hier richten wir bald deine Kurse ein.',
    },
  };
}

extension AppStringsContext on BuildContext {
  AppStrings get strings => AppStrings.of(this);
}
