import 'app_strings.dart';

extension MainStrings on AppStrings {
  String _m(String key) => _mainValues[code]?[key] ?? _mainValues['en']![key]!;

  String get tabHome => _m('tabHome');
  String get tabCourses => _m('tabCourses');
  String get tabWords => _m('tabWords');
  String get tabOpportunities => _m('tabOpportunities');
  String get tabProfile => _m('tabProfile');
  String get notificationsTitle => _m('notificationsTitle');
  String get notificationsSubtitle => _m('notificationsSubtitle');
  String get notificationsEmptyTitle => _m('notificationsEmptyTitle');
  String get notificationsEmptyHint => _m('notificationsEmptyHint');
  String get notificationsOpenWords => _m('notificationsOpenWords');
  String get notificationsNext => _m('notificationsNext');
  String notificationFrequency(int days) {
    if (days == 1) return _m('notificationDaily');
    if (days == 7) return _m('notificationWeekly');
    return _m('notificationEveryDays').replaceAll('{n}', days.toString());
  }

  String notificationIntervalMinutes(int minutes) {
    if (minutes <= 0) return '';
    if (minutes % 1440 == 0) {
      final days = minutes ~/ 1440;
      if (days == 1) return _m('notificationDaily');
      if (days == 7) return _m('notificationWeekly');
      if (code == 'ar' && days == 2) return 'كل يومين';
      return _m('notificationEveryDays').replaceAll('{n}', days.toString());
    }
    if (minutes % 60 == 0) {
      final hours = minutes ~/ 60;
      return switch (code) {
        'ar' => hours == 1
            ? 'كل ساعة'
            : hours == 2
            ? 'كل ساعتين'
            : hours <= 10
            ? 'كل $hours ساعات'
            : 'كل $hours ساعة',
        'de' => hours == 1 ? 'Stündlich' : 'Alle $hours Std.',
        _ => hours == 1 ? 'Every hour' : 'Every $hours hours',
      };
    }
    return switch (code) {
      'ar' => minutes == 1
          ? 'كل دقيقة'
          : minutes == 2
          ? 'كل دقيقتين'
          : minutes <= 10
          ? 'كل $minutes دقائق'
          : 'كل $minutes دقيقة',
      'de' => minutes == 1 ? 'Jede Minute' : 'Alle $minutes Min.',
      _ => minutes == 1 ? 'Every minute' : 'Every $minutes min',
    };
  }

  String get comingSoon => _m('comingSoon');
  String get comingSoonTitle => _m('comingSoonTitle');
  String get comingSoonSubtitle => _m('comingSoonSubtitle');
  String get comingSoonOpportunitiesDesc => _m('comingSoonOpportunitiesDesc');
  String get comingSoonBackHome => _m('comingSoonBackHome');

  String get profileTitle => _m('profileTitle');
  String get profileSubtitle => _m('profileSubtitle');
  String get profileProgress => _m('profileProgress');
  String get profileLessons => _m('profileLessons');
  String get profileStudyHours => _m('profileStudyHours');
  String get profileSettings => _m('profileSettings');
  String get profileAppearance => _m('profileAppearance');
  String get profileAppearanceHint => _m('profileAppearanceHint');
  String get themeLight => _m('themeLight');
  String get themeDark => _m('themeDark');
  String get themeSystem => _m('themeSystem');
  String get profileLanguage => _m('profileLanguage');
  String get profileLanguageHint => _m('profileLanguageHint');
  String get profileFeedback => _m('profileFeedback');
  String get profileFeedbackHint => _m('profileFeedbackHint');
  String get profileFeedbackSetup => _m('profileFeedbackSetup');
  String get profileFeedbackNotSent => _m('profileFeedbackNotSent');
  String get profileEditName => _m('profileEditName');
  String get notificationsTestSend => _m('notificationsTestSend');
  String get notificationsTestSent => _m('notificationsTestSent');
  String get notificationsFirebaseOnline => _m('notificationsFirebaseOnline');
  String get notificationsOfflineReady => _m('notificationsOfflineReady');
  String get notificationsPushSection => _m('notificationsPushSection');
  String get notificationsVocabSection => _m('notificationsVocabSection');
  String get notificationsMarkAllRead => _m('notificationsMarkAllRead');
  String get profileNotificationsSection => _m('profileNotificationsSection');
  String get profilePushTitle => _m('profilePushTitle');
  String get profilePushHint => _m('profilePushHint');
  String get profileDailyReminder => _m('profileDailyReminder');
  String get profileDailyReminderHint => _m('profileDailyReminderHint');
  String get profileTestNotif => _m('profileTestNotif');
  String get profileMasteryTitle => _m('profileMasteryTitle');
  String get profileMasteredWords => _m('profileMasteredWords');
  String get profileDueWords => _m('profileDueWords');
  String get profileFeedbackRate => _m('profileFeedbackRate');
  String get profileFeedbackPlaceholder => _m('profileFeedbackPlaceholder');
  String get profileFeedbackSend => _m('profileFeedbackSend');
  String get profileFeedbackSent => _m('profileFeedbackSent');
  String get profileFeedbackQueued => _m('profileFeedbackQueued');
  String get homeAnkiDueTitle => _m('homeAnkiDueTitle');
  String get homeAnkiAllCaughtUp => _m('homeAnkiAllCaughtUp');
  String homeAnkiDueSub(int count) =>
      _m('homeAnkiDueSub').replaceAll('{n}', count.toString());
  String get homeWeeklyPulse => _m('homeWeeklyPulse');

  String get opportunitiesTitle => _m('opportunitiesTitle');
  String get opportunitiesSubtitle => _m('opportunitiesSubtitle');
  String get kindAusbildung => _m('kindAusbildung');
  String get kindRemote => _m('kindRemote');
  String get searchHint => _m('searchHint');

  String get fieldAll => _m('fieldAll');
  String get fieldNursing => _m('fieldNursing');
  String get fieldIt => _m('fieldIt');
  String get fieldHotel => _m('fieldHotel');
  String get fieldElectric => _m('fieldElectric');
  String get fieldBusiness => _m('fieldBusiness');
  String get fieldLogistics => _m('fieldLogistics');
  String get fieldCallCenter => _m('fieldCallCenter');
  String get fieldTranslation => _m('fieldTranslation');
  String get fieldGerman => _m('fieldGerman');

  String get egyptOnly => _m('egyptOnly');
  String get retry => _m('retry');
  String get errorTitle => _m('errorTitle');
  String get errorMessage => _m('errorMessage');
  String get emptyTitle => _m('emptyTitle');
  String get emptyMessage => _m('emptyMessage');
  String get sourceBa => _m('sourceBa');
  String get sourceRemotive => _m('sourceRemotive');
  String get cachedOffline => _m('cachedOffline');

  String lastDays(int days) {
    return switch (code) {
      'ar' => 'آخر $days يوم',
      'de' => 'Letzte $days Tage',
      _ => 'Last $days days',
    };
  }

  String startsOn(String date) {
    return switch (code) {
      'ar' => 'البداية: $date',
      'de' => 'Beginn: $date',
      _ => 'Starts: $date',
    };
  }

  String sourceLabel(String name) {
    return switch (code) {
      'ar' => 'المصدر: $name',
      'de' => 'Quelle: $name',
      _ => 'Source: $name',
    };
  }

  String daysAgo(int days) {
    switch (code) {
      case 'ar':
        if (days == 0) return 'النهارده';
        if (days == 1) return 'امبارح';
        if (days == 2) return 'من يومين';
        if (days <= 10) return 'من $days أيام';
        return 'من $days يوم';
      case 'de':
        if (days == 0) return 'Heute';
        if (days == 1) return 'Gestern';
        return 'vor $days Tagen';
      default:
        if (days == 0) return 'Today';
        if (days == 1) return 'Yesterday';
        return '$days days ago';
    }
  }
}

const Map<String, Map<String, String>> _mainValues = {
  'ar': {
    'tabHome': 'الرئيسية',
    'tabCourses': 'كورساتي',
    'tabWords': 'الكلمات',
    'tabOpportunities': 'الفرص',
    'tabProfile': 'حسابي',
    'notificationsTitle': 'الإشعارات',
    'notificationsSubtitle': 'تذكيرات مراجعة كلماتك وجملك',
    'notificationsEmptyTitle': 'مفيش تذكيرات لسه',
    'notificationsEmptyHint': 'أضف تذكيرًا لكلمة أو جملة من صفحة الكلمات.',
    'notificationsOpenWords': 'افتح الكلمات',
    'notificationsNext': 'التذكير القادم',
    'notificationDaily': 'يوميًا',
    'notificationWeekly': 'أسبوعيًا',
    'notificationEveryDays': 'كل {n} أيام',
    'profileTitle': 'حسابي',
    'profileSubtitle': 'تابع تقدمك واضبط تجربتك التعليمية',
    'profileProgress': 'إنجازاتك',
    'profileLessons': 'دروس مكتملة',
    'profileStudyHours': 'ساعات مذاكرة',
    'profileSettings': 'تخصيص التطبيق',
    'profileAppearance': 'مظهر التطبيق',
    'profileAppearanceHint': 'اختر الشكل المناسب لك',
    'themeLight': 'فاتح',
    'themeDark': 'داكن',
    'themeSystem': 'النظام',
    'profileLanguage': 'لغة التطبيق',
    'profileLanguageHint': 'اختر لغة الواجهة',
    'profileFeedback': 'شاركنا رأيك',
    'profileFeedbackHint': 'اقتراحك يساعدنا نطوّر Deutschawy',
    'profileFeedbackSetup': 'إعداد Firebase مطلوب',
    'profileFeedbackNotSent':
        'إرسال الملاحظات غير متاح حاليًا. اربط Firebase أولًا، ولم يتم إرسال أي شيء.',
    'profileEditName': 'تعديل الاسم',
    'notificationsTestSend': 'جرّب إشعار الآن',
    'notificationsTestSent': 'تم إرسال إشعار تجريبي إلى شريط الإشعارات.',
    'notificationsFirebaseOnline': 'التنبيهات مفعّلة وتصلك في شريط الإشعارات',
    'notificationsOfflineReady': 'تذكيرات المراجعة مفعّلة وتصلك في موعدها',
    'notificationsPushSection': 'التنبيهات والتحديثات',
    'notificationsVocabSection': 'تذكيرات مراجعة الكلمات',
    'notificationsMarkAllRead': 'تحديد الكل كمقروء',
    'profileNotificationsSection': 'الإشعارات والتذكير',
    'profilePushTitle': 'تنبيهات الدروس والتحديثات',
    'profilePushHint': 'استقبل تنبيهات المراجعة والمزايا الجديدة أعلى الشاشة',
    'profileDailyReminder': 'تذكير المذاكرة اليومي',
    'profileDailyReminderHint': 'يصلك إشعار تذكير يومي في الوقت اللي تختاره',
    'profileTestNotif': 'جرّب الإشعار الآن',
    'profileMasteryTitle': 'مستوى حفظ كلماتك (Anki)',
    'profileMasteredWords': 'متقن',
    'profileDueWords': 'مستحق للمراجعة',
    'profileFeedbackRate': 'تقييمك للتطبيق',
    'profileFeedbackPlaceholder': 'اكتب اقتراحك أو ملاحظتك هنا...',
    'profileFeedbackSend': 'إرسال الملاحظة',
    'profileFeedbackSent': 'شكرًا لك! تم إرسال ملاحظتك بنجاح.',
    'profileFeedbackQueued': 'تم حفظ ملاحظتك وسيتم إرسالها تلقائيًا عند توفر الإنترنت.',
    'homeAnkiDueTitle': 'مراجعة Anki',
    'homeAnkiAllCaughtUp': 'ممتاز! مفيش كلمات متأخرة',
    'homeAnkiDueSub': '{n} كلمة مستحقة الآن',
    'homeWeeklyPulse': 'نشاط الأسبوع',
    'comingSoon': 'هتتضاف قريب',
    'comingSoonTitle': 'الميزة دي هتنزل قريب!',
    'comingSoonSubtitle': 'بنجهزلك تجربة قوية ومختلفة في التحديث الجاي.',
    'comingSoonOpportunitiesDesc':
        'قريباً هتقدر تتابع أحدث فرص الأوسبيلدونغ والشغل بالألماني وتفلترها حسب مجالك بسهولة.',
    'comingSoonBackHome': 'ارجع للرئيسية',
    'opportunitiesTitle': 'فرص الأوسبيلدونغ والشغل',
    'opportunitiesSubtitle':
        'أحدث الفرص بتتحدث لوحدها، اختار المجال وفلتر زي ما تحب.',
    'kindAusbildung': 'أوسبيلدونغ في ألمانيا',
    'kindRemote': 'شغل من مصر',
    'searchHint': 'دوّر على مهنة (مثلا Mechatroniker)',
    'fieldAll': 'الكل',
    'fieldNursing': 'تمريض',
    'fieldIt': 'IT وبرمجة',
    'fieldHotel': 'فنادق ومطاعم',
    'fieldElectric': 'كهرباء',
    'fieldBusiness': 'تجارة وإدارة',
    'fieldLogistics': 'لوجستيات',
    'fieldCallCenter': 'كول سنتر',
    'fieldTranslation': 'ترجمة',
    'fieldGerman': 'بالألماني',
    'egyptOnly': 'مناسب من مصر',
    'retry': 'حاول تاني',
    'errorTitle': 'حصلت مشكلة',
    'errorMessage': 'مقدرناش نجيب الفرص. اتأكد من النت وحاول تاني.',
    'emptyTitle': 'مفيش نتايج',
    'emptyMessage': 'جرّب مجال تاني أو وسّع فترة البحث.',
    'sourceBa': 'Bundesagentur für Arbeit',
    'sourceRemotive': 'Remotive',
    'cachedOffline': 'بتعرض بيانات محفوظة؛ مفيش اتصال حاليًا.',
  },
  'en': {
    'tabHome': 'Home',
    'tabCourses': 'Courses',
    'tabWords': 'Words',
    'tabOpportunities': 'Jobs',
    'tabProfile': 'Profile',
    'notificationsTitle': 'Notifications',
    'notificationsSubtitle': 'Reminders to review your saved words',
    'notificationsEmptyTitle': 'No reminders yet',
    'notificationsEmptyHint':
        'Add a reminder to a word or phrase from the Words page.',
    'notificationsOpenWords': 'Open words',
    'notificationsNext': 'Next reminder',
    'notificationDaily': 'Daily',
    'notificationWeekly': 'Weekly',
    'notificationEveryDays': 'Every {n} days',
    'profileTitle': 'Your profile',
    'profileSubtitle': 'Track your progress and personalize your learning',
    'profileProgress': 'Your progress',
    'profileLessons': 'Lessons completed',
    'profileStudyHours': 'Study hours',
    'profileSettings': 'App preferences',
    'profileAppearance': 'Appearance',
    'profileAppearanceHint': 'Choose the look that works for you',
    'themeLight': 'Light',
    'themeDark': 'Dark',
    'themeSystem': 'System',
    'profileLanguage': 'App language',
    'profileLanguageHint': 'Choose your interface language',
    'profileFeedback': 'Share feedback',
    'profileFeedbackHint': 'Help us improve Deutschawy',
    'profileFeedbackSetup': 'Firebase setup required',
    'profileFeedbackNotSent':
        'Feedback cannot be submitted yet. Connect Firebase first; nothing was sent.',
    'profileEditName': 'Edit name',
    'notificationsTestSend': 'Send test notification',
    'notificationsTestSent': 'Test notification sent to your shade.',
    'notificationsFirebaseOnline': 'Notifications are active and ready',
    'notificationsOfflineReady': 'Word and review reminders are active',
    'notificationsPushSection': 'Alerts & Updates',
    'notificationsVocabSection': 'Vocabulary Review Reminders',
    'notificationsMarkAllRead': 'Mark all read',
    'profileNotificationsSection': 'Notifications & Reminders',
    'profilePushTitle': 'Lesson & Update Alerts',
    'profilePushHint': 'Receive reminders and new updates in your notification shade',
    'profileDailyReminder': 'Daily Study Reminder',
    'profileDailyReminderHint': 'Daily reminder notification at your chosen time',
    'profileTestNotif': 'Try notification now',
    'profileMasteryTitle': 'Vocabulary Mastery (Anki)',
    'profileMasteredWords': 'Mastered',
    'profileDueWords': 'Due now',
    'profileFeedbackRate': 'Rate your experience',
    'profileFeedbackPlaceholder': 'Write your suggestion or feedback...',
    'profileFeedbackSend': 'Send Feedback',
    'profileFeedbackSent': 'Thank you! Your feedback was sent.',
    'profileFeedbackQueued': 'Saved and will send automatically once online.',
    'homeAnkiDueTitle': 'Anki Review',
    'homeAnkiAllCaughtUp': 'All caught up!',
    'homeAnkiDueSub': '{n} words due now',
    'homeWeeklyPulse': 'Weekly pulse',
    'comingSoon': 'Coming soon',
    'comingSoonTitle': 'This feature is coming soon!',
    'comingSoonSubtitle': 'We are crafting something special for an upcoming update.',
    'comingSoonOpportunitiesDesc':
        'Soon you will browse verified Ausbildung and German-speaking jobs filtered by your field.',
    'comingSoonBackHome': 'Back to Home',
    'opportunitiesTitle': 'Ausbildung & work',
    'opportunitiesSubtitle':
        'The latest openings, refreshed live. Pick a field and filter as you like.',
    'kindAusbildung': 'Ausbildung in Germany',
    'kindRemote': 'Work from Egypt',
    'searchHint': 'Search a profession (e.g. Mechatroniker)',
    'fieldAll': 'All',
    'fieldNursing': 'Nursing',
    'fieldIt': 'IT',
    'fieldHotel': 'Hotel & Gastro',
    'fieldElectric': 'Electrical',
    'fieldBusiness': 'Business',
    'fieldLogistics': 'Logistics',
    'fieldCallCenter': 'Call center',
    'fieldTranslation': 'Translation',
    'fieldGerman': 'German-speaking',
    'egyptOnly': 'Open to Egypt',
    'retry': 'Try again',
    'errorTitle': 'Something went wrong',
    'errorMessage':
        'We could not load the openings. Check your connection and try again.',
    'emptyTitle': 'No results',
    'emptyMessage': 'Try another field or a longer period.',
    'sourceBa': 'Bundesagentur für Arbeit',
    'sourceRemotive': 'Remotive',
    'cachedOffline': 'Showing saved results; currently offline.',
  },
  'de': {
    'tabHome': 'Start',
    'tabCourses': 'Kurse',
    'tabWords': 'Wörter',
    'tabOpportunities': 'Chancen',
    'tabProfile': 'Profil',
    'notificationsTitle': 'Benachrichtigungen',
    'notificationsSubtitle': 'Erinnerungen zum Wiederholen deiner Wörter',
    'notificationsEmptyTitle': 'Noch keine Erinnerungen',
    'notificationsEmptyHint':
        'Füge auf der Wörter-Seite eine Erinnerung hinzu.',
    'notificationsOpenWords': 'Wörter öffnen',
    'notificationsNext': 'Nächste Erinnerung',
    'notificationDaily': 'Täglich',
    'notificationWeekly': 'Wöchentlich',
    'notificationEveryDays': 'Alle {n} Tage',
    'profileTitle': 'Dein Profil',
    'profileSubtitle': 'Verfolge deinen Fortschritt und passe die App an',
    'profileProgress': 'Dein Fortschritt',
    'profileLessons': 'Abgeschlossene Lektionen',
    'profileStudyHours': 'Lernstunden',
    'profileSettings': 'App-Einstellungen',
    'profileAppearance': 'Darstellung',
    'profileAppearanceHint': 'Wähle dein bevorzugtes Design',
    'themeLight': 'Hell',
    'themeDark': 'Dunkel',
    'themeSystem': 'System',
    'profileLanguage': 'App-Sprache',
    'profileLanguageHint': 'Sprache der Oberfläche auswählen',
    'profileFeedback': 'Feedback senden',
    'profileFeedbackHint': 'Hilf uns, Deutschawy zu verbessern',
    'profileFeedbackSetup': 'Firebase-Einrichtung erforderlich',
    'profileFeedbackNotSent':
        'Feedback kann noch nicht gesendet werden. Verbinde zuerst Firebase; es wurde nichts gesendet.',
    'profileEditName': 'Name bearbeiten',
    'notificationsTestSend': 'Testbenachrichtigung senden',
    'notificationsTestSent': 'Testbenachrichtigung gesendet.',
    'notificationsFirebaseOnline': 'Benachrichtigungen sind aktiv',
    'notificationsOfflineReady': 'Wort- und Lernerinnerungen sind aktiv',
    'notificationsPushSection': 'Hinweise & Updates',
    'notificationsVocabSection': 'Vokabel-Erinnerungen',
    'notificationsMarkAllRead': 'Alle gelesen',
    'profileNotificationsSection': 'Benachrichtigungen',
    'profilePushTitle': 'Lektions- & Update-Hinweise',
    'profilePushHint': 'Erhalte Lernhinweise in deiner Benachrichtigungsleiste',
    'profileDailyReminder': 'Tägliche Lernerinnerung',
    'profileDailyReminderHint': 'Tägliche Erinnerung zu deiner Wunschzeit',
    'profileTestNotif': 'Jetzt testen',
    'profileMasteryTitle': 'Wortschatz-Fortschritt (Anki)',
    'profileMasteredWords': 'Gemeistert',
    'profileDueWords': 'Fällig',
    'profileFeedbackRate': 'Deine Bewertung',
    'profileFeedbackPlaceholder': 'Schreibe deinen Vorschlag oder dein Feedback...',
    'profileFeedbackSend': 'Feedback senden',
    'profileFeedbackSent': 'Danke! Dein Feedback wurde gesendet.',
    'profileFeedbackQueued': 'Gespeichert – wird automatisch gesendet, sobald du online bist.',
    'homeAnkiDueTitle': 'Anki-Wiederholung',
    'homeAnkiAllCaughtUp': 'Alles erledigt!',
    'homeAnkiDueSub': '{n} Wörter fällig',
    'homeWeeklyPulse': 'Wochenaktivität',
    'comingSoon': 'Kommt bald',
    'comingSoonTitle': 'Diese Funktion kommt bald!',
    'comingSoonSubtitle': 'Wir arbeiten an etwas Besonderem für das nächste Update.',
    'comingSoonOpportunitiesDesc':
        'Bald findest du hier aktuelle Ausbildungs- und Jobchancen passend zu deinem Fachbereich.',
    'comingSoonBackHome': 'Zur Startseite',
    'opportunitiesTitle': 'Ausbildung & Arbeit',
    'opportunitiesSubtitle':
        'Die neuesten Angebote, live aktualisiert. Wähle ein Feld und filtere nach Wunsch.',
    'kindAusbildung': 'Ausbildung in Deutschland',
    'kindRemote': 'Arbeit aus Ägypten',
    'searchHint': 'Beruf suchen (z. B. Mechatroniker)',
    'fieldAll': 'Alle',
    'fieldNursing': 'Pflege',
    'fieldIt': 'IT',
    'fieldHotel': 'Hotel & Gastro',
    'fieldElectric': 'Elektro',
    'fieldBusiness': 'Kaufmännisch',
    'fieldLogistics': 'Logistik',
    'fieldCallCenter': 'Callcenter',
    'fieldTranslation': 'Übersetzung',
    'fieldGerman': 'Deutschsprachig',
    'egyptOnly': 'Aus Ägypten möglich',
    'retry': 'Erneut versuchen',
    'errorTitle': 'Etwas ist schiefgelaufen',
    'errorMessage':
        'Die Angebote konnten nicht geladen werden. Prüfe deine Verbindung und versuche es erneut.',
    'emptyTitle': 'Keine Ergebnisse',
    'emptyMessage': 'Versuche ein anderes Feld oder einen längeren Zeitraum.',
    'sourceBa': 'Bundesagentur für Arbeit',
    'sourceRemotive': 'Remotive',
    'cachedOffline': 'Gespeicherte Ergebnisse – derzeit offline.',
  },
};
