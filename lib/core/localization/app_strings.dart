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

  String get loginTitle => _t('loginTitle');
  String get loginSubtitle => _t('loginSubtitle');
  String get registerTitle => _t('registerTitle');
  String get registerSubtitle => _t('registerSubtitle');
  String get fullName => _t('fullName');
  String get fullNameHint => _t('fullNameHint');
  String get email => _t('email');
  String get emailHint => _t('emailHint');
  String get password => _t('password');
  String get passwordHint => _t('passwordHint');
  String get confirmPassword => _t('confirmPassword');
  String get confirmPasswordHint => _t('confirmPasswordHint');
  String get forgotPassword => _t('forgotPassword');
  String get noAccount => _t('noAccount');
  String get haveAccount => _t('haveAccount');
  String get forgetTitle => _t('forgetTitle');
  String get forgetSubtitle => _t('forgetSubtitle');
  String get sendLink => _t('sendLink');
  String get checkEmailTitle => _t('checkEmailTitle');
  String get checkEmailSubtitle => _t('checkEmailSubtitle');
  String get backToLogin => _t('backToLogin');

  String get fieldRequired => _t('fieldRequired');
  String get invalidEmail => _t('invalidEmail');
  String get invalidName => _t('invalidName');
  String get passwordTooShort => _t('passwordTooShort');
  String get passwordsMismatch => _t('passwordsMismatch');

  String get passwordStrength => _t('passwordStrength');
  String get strengthWeak => _t('strengthWeak');
  String get strengthMedium => _t('strengthMedium');
  String get strengthStrong => _t('strengthStrong');

  String get otpTitle => _t('otpTitle');
  String get otpSubtitle => _t('otpSubtitle');
  String get verify => _t('verify');
  String get didntGetCode => _t('didntGetCode');
  String get resend => _t('resend');
  String get resendIn => _t('resendIn');
  String get accountCreatedTitle => _t('accountCreatedTitle');
  String get accountCreatedSubtitle => _t('accountCreatedSubtitle');
  String get startLearning => _t('startLearning');

  String get homeTitle => _t('homeTitle');
  String get homeWelcome => _t('homeWelcome');

  String get otpResent => _t('otpResent');
  String get otpInvalidOrExpired => _t('otpInvalidOrExpired');
  String get invalidCredentials => _t('invalidCredentials');
  String get emailNotConfirmed => _t('emailNotConfirmed');
  String get emailAlreadyInUse => _t('emailAlreadyInUse');
  String get rateLimitExceeded => _t('rateLimitExceeded');
  String get networkError => _t('networkError');
  String get authGenericError => _t('authGenericError');
  String get resetPasswordTitle => _t('resetPasswordTitle');
  String get resetPasswordSubtitle => _t('resetPasswordSubtitle');
  String get newPassword => _t('newPassword');
  String get newPasswordHint => _t('newPasswordHint');
  String get updatePassword => _t('updatePassword');
  String get passwordUpdated => _t('passwordUpdated');
  String get sendCode => _t('sendCode');
  String get accountSectionTitle => _t('accountSectionTitle');
  String get signedInAs => _t('signedInAs');
  String get cloudSynced => _t('cloudSynced');
  String get signOut => _t('signOut');
  String get signOutConfirmTitle => _t('signOutConfirmTitle');
  String get signOutConfirmMessage => _t('signOutConfirmMessage');
  String get signOutAllDevices => _t('signOutAllDevices');
  String get syncNow => _t('syncNow');
  String get syncSuccess => _t('syncSuccess');
  String get loggingIn => _t('loggingIn');
  String get loggingInHint1 => _t('loggingInHint1');
  String get loggingInHint2 => _t('loggingInHint2');
  String get loggingInHint3 => _t('loggingInHint3');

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
      'loginTitle': 'نورتنا من تاني',
      'loginSubtitle':
          'كمّل رحلتك في تعلم الألماني من نفس المكان اللي وقفت عنده.',
      'registerTitle': 'ابدأ رحلتك معانا',
      'registerSubtitle':
          'حساب واحد وكل كورساتك وكلماتك وإنجازاتك في مكان واحد.',
      'fullName': 'الاسم بالكامل',
      'fullNameHint': 'اكتب اسمك',
      'email': 'البريد الإلكتروني',
      'emailHint': 'name@example.com',
      'password': 'كلمة السر',
      'passwordHint': 'اكتب كلمة السر',
      'confirmPassword': 'تأكيد كلمة السر',
      'confirmPasswordHint': 'اكتب كلمة السر تاني',
      'forgotPassword': 'نسيت كلمة السر؟',
      'noAccount': 'معندكش حساب؟',
      'haveAccount': 'عندك حساب بالفعل؟',
      'forgetTitle': 'استرجع حسابك',
      'forgetSubtitle': 'اكتب بريدك وهنبعتلك لينك تختار منه كلمة سر جديدة.',
      'sendLink': 'ابعتلي اللينك',
      'checkEmailTitle': 'شوف إيميلك',
      'checkEmailSubtitle': 'بعتنا لينك استرجاع كلمة السر على',
      'backToLogin': 'الرجوع لتسجيل الدخول',
      'fieldRequired': 'الحقل ده مطلوب',
      'invalidEmail': 'البريد الإلكتروني مش صحيح',
      'invalidName': 'اكتب اسمك بشكل صحيح',
      'passwordTooShort': 'كلمة السر لازم تكون 8 حروف على الأقل',
      'passwordsMismatch': 'كلمتين السر مش متطابقين',
      'passwordStrength': 'قوة كلمة السر',
      'strengthWeak': 'ضعيفة',
      'strengthMedium': 'متوسطة',
      'strengthStrong': 'قوية',
      'otpTitle': 'أكد حسابك',
      'otpSubtitle': 'دخلنا كود من 6 أرقام على',
      'verify': 'تأكيد',
      'didntGetCode': 'ماوصلكش الكود؟',
      'resend': 'ابعت تاني',
      'resendIn': 'ابعت تاني بعد',
      'accountCreatedTitle': 'تم إنشاء حسابك بنجاح',
      'accountCreatedSubtitle': 'أهلا بيك في دويتشاوي، يلا نبدأ نتعلم ألماني.',
      'startLearning': 'يلا نتعلم',
      'homeTitle': 'الرئيسية',
      'homeWelcome': 'أهلا بيك في دويتشاوي، هنجهز كورساتك هنا قريب.',
      'otpResent': 'تم إرسال كود تأكيد جديد من 6 أرقام إلى بريدك.',
      'otpInvalidOrExpired': 'الكود غير صحيح أو انتهت صلاحيته. جرّب مرة تانية.',
      'invalidCredentials': 'البريد الإلكتروني أو كلمة السر غير صحيحة.',
      'emailNotConfirmed': 'حسابك محتاج تأكيد بالكود اللي وصلك على الإيميل.',
      'emailAlreadyInUse': 'البريد الإلكتروني مسجل بالفعل. سجّل دخولك.',
      'rateLimitExceeded': 'بعتّ طلبات كتير، استنى شوية وحاول تاني.',
      'networkError': 'تعذر الاتصال بالخادم، اتأكد من الإنترنت.',
      'authGenericError': 'حصلت مشكلة غير متوقعة، حاول مرة تانية.',
      'resetPasswordTitle': 'كلمة سر جديدة',
      'resetPasswordSubtitle': 'دخل كود الـ 6 أرقام اللي وصلك على بريدك واختر كلمة سر جديدة.',
      'newPassword': 'كلمة السر الجديدة',
      'newPasswordHint': 'اكتب كلمة السر الجديدة',
      'updatePassword': 'تحديث كلمة السر',
      'passwordUpdated': 'تم تحديث كلمة السر بنجاح، تقدر تسجل دخولك دلوقتي.',
      'sendCode': 'ابعتلي الكود',
      'accountSectionTitle': 'الحساب والأمان',
      'signedInAs': 'مسجل الدخول بحساب',
      'cloudSynced': 'بياناتك محفوظة ومزامنة بأمان على السحابة',
      'signOut': 'تسجيل الخروج',
      'signOutConfirmTitle': 'تسجيل الخروج؟',
      'signOutConfirmMessage': 'تقدر ترجع تدخل في أي وقت وكل بياناتك محفوظة في حسابك.',
      'signOutAllDevices': 'تسجيل الخروج من كل الأجهزة',
      'syncNow': 'مزامنة البيانات الآن',
      'syncSuccess': 'تمت مزامنة بياناتك مع السحابة بنجاح.',
      'loggingIn': 'جاري تسجيل الدخول...',
      'loggingInHint1': 'بنطمن على بيانات حسابك بأمان',
      'loggingInHint2': 'بنحضّرلك كورساتك وكلماتك المحفوظة',
      'loggingInHint3': 'ثواني وهنكمّل رحلة الألماني!',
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
      'loginTitle': 'Welcome back',
      'loginSubtitle': 'Pick up your German journey right where you left off.',
      'registerTitle': 'Start your journey',
      'registerSubtitle':
          'One account for your courses, words and achievements.',
      'fullName': 'Full name',
      'fullNameHint': 'Enter your name',
      'email': 'Email',
      'emailHint': 'name@example.com',
      'password': 'Password',
      'passwordHint': 'Enter your password',
      'confirmPassword': 'Confirm password',
      'confirmPasswordHint': 'Re-enter your password',
      'forgotPassword': 'Forgot password?',
      'noAccount': "Don't have an account?",
      'haveAccount': 'Already have an account?',
      'forgetTitle': 'Reset your password',
      'forgetSubtitle':
          "Enter your email and we'll send you a link to choose a new password.",
      'sendLink': 'Send link',
      'checkEmailTitle': 'Check your email',
      'checkEmailSubtitle': 'We sent a password reset link to',
      'backToLogin': 'Back to log in',
      'fieldRequired': 'This field is required',
      'invalidEmail': 'Enter a valid email address',
      'invalidName': 'Enter your full name',
      'passwordTooShort': 'Password must be at least 8 characters',
      'passwordsMismatch': 'Passwords do not match',
      'passwordStrength': 'Password strength',
      'strengthWeak': 'Weak',
      'strengthMedium': 'Medium',
      'strengthStrong': 'Strong',
      'otpTitle': 'Verify your account',
      'otpSubtitle': 'We sent a 6-digit code to',
      'verify': 'Verify',
      'didntGetCode': "Didn't get the code?",
      'resend': 'Resend',
      'resendIn': 'Resend in',
      'accountCreatedTitle': 'Account created successfully',
      'accountCreatedSubtitle':
          "Welcome to Deutschawy. Let's start learning German.",
      'startLearning': 'Start learning',
      'homeTitle': 'Home',
      'homeWelcome':
          'Welcome to Deutschawy. Your courses will be set up here soon.',
      'otpResent': 'A new 6-digit verification code was sent to your email.',
      'otpInvalidOrExpired': 'Invalid or expired 6-digit code. Please try again.',
      'invalidCredentials': 'Incorrect email or password.',
      'emailNotConfirmed': 'Please verify your account using the 6-digit email code.',
      'emailAlreadyInUse': 'An account with this email already exists. Please log in.',
      'rateLimitExceeded': 'Too many attempts. Please wait a moment and try again.',
      'networkError': 'Connection failed. Check your internet and try again.',
      'authGenericError': 'Something went wrong. Please try again.',
      'resetPasswordTitle': 'Choose new password',
      'resetPasswordSubtitle':
          'Enter the 6-digit code sent to your email and set a new password.',
      'newPassword': 'New password',
      'newPasswordHint': 'Enter your new password',
      'updatePassword': 'Update password',
      'passwordUpdated': 'Password updated successfully. You can now log in.',
      'sendCode': 'Send code',
      'accountSectionTitle': 'Account & Security',
      'signedInAs': 'Signed in as',
      'cloudSynced': 'Your progress is securely synced to your account',
      'signOut': 'Sign out',
      'signOutConfirmTitle': 'Sign out?',
      'signOutConfirmMessage':
          'Your courses, words, and progress remain safely saved in your account.',
      'signOutAllDevices': 'Sign out from all devices',
      'syncNow': 'Sync now',
      'syncSuccess': 'Your data is synced with the cloud.',
      'loggingIn': 'Signing you in...',
      'loggingInHint1': 'Verifying your account securely',
      'loggingInHint2': 'Loading your courses and saved words',
      'loggingInHint3': 'Almost ready to continue learning!',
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
      'loginTitle': 'Willkommen zurück',
      'loginSubtitle':
          'Setze deine Deutsch-Reise genau dort fort, wo du aufgehört hast.',
      'registerTitle': 'Starte deine Reise',
      'registerSubtitle': 'Ein Konto für deine Kurse, Wörter und Erfolge.',
      'fullName': 'Vollständiger Name',
      'fullNameHint': 'Gib deinen Namen ein',
      'email': 'E-Mail',
      'emailHint': 'name@example.com',
      'password': 'Passwort',
      'passwordHint': 'Gib dein Passwort ein',
      'confirmPassword': 'Passwort bestätigen',
      'confirmPasswordHint': 'Passwort erneut eingeben',
      'forgotPassword': 'Passwort vergessen?',
      'noAccount': 'Noch kein Konto?',
      'haveAccount': 'Schon ein Konto?',
      'forgetTitle': 'Passwort zurücksetzen',
      'forgetSubtitle':
          'Gib deine E-Mail ein und wir senden dir einen Link, um ein neues Passwort zu wählen.',
      'sendLink': 'Link senden',
      'checkEmailTitle': 'Prüfe dein Postfach',
      'checkEmailSubtitle':
          'Wir haben einen Link zum Zurücksetzen des Passworts gesendet an',
      'backToLogin': 'Zurück zur Anmeldung',
      'fieldRequired': 'Dieses Feld ist erforderlich',
      'invalidEmail': 'Gib eine gültige E-Mail-Adresse ein',
      'invalidName': 'Gib deinen vollständigen Namen ein',
      'passwordTooShort': 'Das Passwort muss mindestens 8 Zeichen haben',
      'passwordsMismatch': 'Die Passwörter stimmen nicht überein',
      'passwordStrength': 'Passwortstärke',
      'strengthWeak': 'Schwach',
      'strengthMedium': 'Mittel',
      'strengthStrong': 'Stark',
      'otpTitle': 'Konto bestätigen',
      'otpSubtitle': 'Wir haben einen 6-stelligen Code gesendet an',
      'verify': 'Bestätigen',
      'didntGetCode': 'Keinen Code erhalten?',
      'resend': 'Erneut senden',
      'resendIn': 'Erneut senden in',
      'accountCreatedTitle': 'Konto erfolgreich erstellt',
      'accountCreatedSubtitle':
          'Willkommen bei Deutschawy. Lass uns Deutsch lernen.',
      'startLearning': 'Jetzt lernen',
      'homeTitle': 'Start',
      'homeWelcome':
          'Willkommen bei Deutschawy. Hier richten wir bald deine Kurse ein.',
      'otpResent': 'Ein neuer 6-stelliger Code wurde an deine E-Mail gesendet.',
      'otpInvalidOrExpired':
          'Der 6-stellige Code ist ungültig oder abgelaufen. Bitte erneut versuchen.',
      'invalidCredentials': 'E-Mail oder Passwort ist falsch.',
      'emailNotConfirmed':
          'Bitte bestätige dein Konto zuerst mit dem 6-stelligen Code.',
      'emailAlreadyInUse':
          'Ein Konto mit dieser E-Mail existiert bereits. Bitte melde dich an.',
      'rateLimitExceeded':
          'Zu viele Versuche. Bitte warte kurz und versuche es erneut.',
      'networkError':
          'Verbindung fehlgeschlagen. Prüfe dein Internet und versuche es erneut.',
      'authGenericError':
          'Etwas ist schiefgelaufen. Bitte versuche es erneut.',
      'resetPasswordTitle': 'Neues Passwort wählen',
      'resetPasswordSubtitle':
          'Gib den 6-stelligen Code aus deiner E-Mail ein und wähle ein neues Passwort.',
      'newPassword': 'Neues Passwort',
      'newPasswordHint': 'Neues Passwort eingeben',
      'updatePassword': 'Passwort aktualisieren',
      'passwordUpdated':
          'Passwort erfolgreich aktualisiert. Du kannst dich jetzt anmelden.',
      'sendCode': 'Code senden',
      'accountSectionTitle': 'Konto & Sicherheit',
      'signedInAs': 'Angemeldet als',
      'cloudSynced': 'Dein Fortschritt wird sicher in deinem Konto gespeichert',
      'signOut': 'Abmelden',
      'signOutConfirmTitle': 'Abmelden?',
      'signOutConfirmMessage':
          'Deine Kurse, Wörter und Fortschritte bleiben sicher in deinem Konto gespeichert.',
      'signOutAllDevices': 'Auf allen Geräten abmelden',
      'syncNow': 'Jetzt synchronisieren',
      'syncSuccess': 'Deine Daten wurden mit der Cloud synchronisiert.',
      'loggingIn': 'Anmeldung läuft...',
      'loggingInHint1': 'Kontodaten werden sicher geprüft',
      'loggingInHint2': 'Deine Kurse und Wörter werden geladen',
      'loggingInHint3': 'Gleich geht deine Lernreise weiter!',
    },
  };
}

extension AppStringsContext on BuildContext {
  AppStrings get strings => AppStrings.of(this);
}
