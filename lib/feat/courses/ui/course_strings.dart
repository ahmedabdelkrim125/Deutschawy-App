import 'package:flutter/widgets.dart';

class CourseStrings {
  const CourseStrings(this.code);

  final String code;

  static CourseStrings of(BuildContext context) =>
      CourseStrings(Localizations.localeOf(context).languageCode);

  String _value(String key) => _values[code]?[key] ?? _values['en']![key]!;

  String get title => _value('title');
  String get subtitle => _value('subtitle');
  String get addCourse => _value('addCourse');
  String get refresh => _value('refresh');
  String get loading => _value('loading');
  String get progress => _value('progress');
  String get hours => _value('hours');
  String get lesson => _value('lesson');
  String get lessons => _value('lessons');
  String get completed => _value('completed');
  String get locked => _value('locked');
  String get noLessons => _value('noLessons');
  String get openSource => _value('openSource');
  String get dwSource => _value('dwSource');
  String get vhsSource => _value('vhsSource');
  String get addTitle => _value('addTitle');
  String get addSubtitle => _value('addSubtitle');
  String get courseName => _value('courseName');
  String get courseNameHint => _value('courseNameHint');
  String get youtubeUrl => _value('youtubeUrl');
  String get youtubeUrlHint => _value('youtubeUrlHint');
  String get youtubeHint => _value('youtubeHint');
  String get importing => _value('importing');
  String get cancel => _value('cancel');
  String get save => _value('save');
  String get error => _value('error');
  String get level => _value('level');
  String get hoursDone => _value('hoursDone');
  String get hoursTotal => _value('hoursTotal');
  String get sourceUnavailable => _value('sourceUnavailable');
  String get quizTitle => _value('quizTitle');
  String get quizQuestion => _value('quizQuestion');
  String get quizNext => _value('quizNext');
  String get quizSubmit => _value('quizSubmit');
  String get quizScore => _value('quizScore');
  String get quizPassed => _value('quizPassed');
  String get quizFailed => _value('quizFailed');
  String get quizRetry => _value('quizRetry');
  String get quizContinue => _value('quizContinue');
  String get quizNeeded => _value('quizNeeded');
  String get takeQuiz => _value('takeQuiz');
  String get lessonPlayer => _value('lessonPlayer');
  String get lessonPlayerSubtitle => _value('lessonPlayerSubtitle');
  String get minutesWatched => _value('minutesWatched');
  String get preparingVideo => _value('preparingVideo');
  String get fullScreen => _value('fullScreen');
  String get exitFullScreen => _value('exitFullScreen');
  String get continueWatching => _value('continueWatching');
  String get nextLesson => _value('nextLesson');
  String get coverageHint => _value('coverageHint');
  String get lessonDone => _value('lessonDone');
  String get startWatching => _value('startWatching');
  String get currentLesson => _value('currentLesson');
  String get quizReady => _value('quizReady');
  String get resumeLabel => _value('resumeLabel');
  String get minutesShort => _value('minutesShort');
  String get analyzeLink => _value('analyzeLink');
  String get analyzingLink => _value('analyzingLink');
  String get pasteLink => _value('pasteLink');
  String get smartSplitTitle => _value('smartSplitTitle');
  String get smartSplitHint => _value('smartSplitHint');
  String get courseNameOptional => _value('courseNameOptional');
  String get previewStages => _value('previewStages');
  String get deleteCourse => _value('deleteCourse');
  String get deleteCourseConfirm => _value('deleteCourseConfirm');
  String get courseDeleted => _value('courseDeleted');
  String get reminderSetTitle => _value('reminderSetTitle');
  String get reminderSetSubtitle => _value('reminderSetSubtitle');
  String get reminderPickTime => _value('reminderPickTime');
  String get reminderDaily => _value('reminderDaily');
  String get reminderEvery2Days => _value('reminderEvery2Days');
  String get reminderWeekly => _value('reminderWeekly');
  String get reminderCustomMinutes => _value('reminderCustomMinutes');
  String get reminderSave => _value('reminderSave');
  String get reminderDisable => _value('reminderDisable');
  String get reminderSendNow => _value('reminderSendNow');
  String get reminderSavedToast => _value('reminderSavedToast');
  String get reminderDisabledToast => _value('reminderDisabledToast');
  String get reminderSentNowToast => _value('reminderSentNowToast');
  String get reminderPermissionDenied => _value('reminderPermissionDenied');
  String get reminderActive => _value('reminderActive');
  String get builtInCore => _value('builtInCore');
  String watchedOf(int a, int b) =>
      _value('watchedOf').replaceAll('{a}', '$a').replaceAll('{b}', '$b');
  String lessonsDone(int a, int b) =>
      _value('lessonsDone').replaceAll('{a}', '$a').replaceAll('{b}', '$b');

  static const Map<String, Map<String, String>> _values = {
    'ar': {
      'title': 'كورساتي',
      'subtitle': 'اختار مستواك وكمّل رحلتك في الألماني',
      'addCourse': 'إضافة كورس جديد',
      'refresh': 'تحديث القوائم',
      'loading': 'جاري تحميل الدروس...',
      'progress': 'تقدمك',
      'hours': 'ساعة',
      'lesson': 'درس',
      'lessons': 'دروس',
      'completed': 'مكتمل',
      'locked': 'مقفل',
      'noLessons': 'لا توجد دروس فيديو في هذا المستوى حالياً.',
      'openSource': 'افتح محتوى المستوى',
      'dwSource': 'DW Nicos Weg',
      'vhsSource': 'VHS Lernportal',
      'addTitle': 'إضافة كورس جديد',
      'addSubtitle': 'أضف قائمة تشغيل أو فيديو وابدأ التعلّم',
      'courseName': 'اسم الكورس',
      'courseNameHint': 'مثال: الألمانية للمبتدئين',
      'youtubeUrl': 'رابط يوتيوب',
      'youtubeUrlHint': 'رابط قائمة تشغيل أو فيديو أو قناة',
      'youtubeHint':
          'الصق أي رابط كورس (قائمة تشغيل، فيديو، أو قناة) وهنفهمه ونرتبه ونقسمه لمراحل تلقائيًا ونتابع تقدمك.',
      'importing': 'جارٍ تحليل وترتيب الدروس...',
      'analyzeLink': 'تحليل وتقسيم الرابط',
      'analyzingLink': 'جاري فهم الكورس وتقسيمه...',
      'pasteLink': 'لصق',
      'smartSplitTitle': 'تقسيم ذكي لمراحل ومستويات',
      'smartSplitHint': 'تنظيم الدروس في مراحل متدرجة لمتابعة أسهل',
      'courseNameOptional': 'اسم الكورس (اختياري — يُملأ تلقائيًا)',
      'previewStages': 'التقسيم المقترح للكورس:',
      'deleteCourse': 'حذف الكورس',
      'deleteCourseConfirm': 'متأكد إنك عايز تحذف الكورس ده؟ هيتم حذف تقدّمك فيه نهائيًا.',
      'courseDeleted': 'تم حذف الكورس.',
      'reminderSetTitle': 'تذكير مذاكرة الكورس',
      'reminderSetSubtitle': 'اختر الميعاد المناسب وهنفكرك تذاكر الكورس ده بانتظام.',
      'reminderPickTime': 'ميعاد الإشعار',
      'reminderDaily': 'يوميًا في الميعاد ده',
      'reminderEvery2Days': 'كل يومين',
      'reminderWeekly': 'أسبوعيًا',
      'reminderCustomMinutes': 'كل عدة دقائق',
      'reminderSave': 'تفعيل التذكير',
      'reminderDisable': 'إيقاف التذكير',
      'reminderSendNow': 'ابعت إشعار دلوقتي',
      'reminderSavedToast': 'تم ضبط تذكير الكورس بنجاح!',
      'reminderDisabledToast': 'تم إيقاف تذكير الكورس.',
      'reminderSentNowToast': 'تم إرسال إشعار المذاكرة!',
      'reminderPermissionDenied': 'اسمح بالإشعارات لتفعيل تذكير الكورس.',
      'reminderActive': 'تذكير',
      'builtInCore': 'أساسي',
      'cancel': 'إلغاء',
      'save': 'إضافة الكورس',
      'error': 'تعذّر إكمال الطلب. تحقق من اتصال الإنترنت والرابط.',
      'level': 'مستوى',
      'hoursDone': 'منجزة',
      'hoursTotal': 'من',
      'sourceUnavailable': 'تعذر فتح الرابط.',
      'quizTitle': 'اختبار الدرس',
      'quizQuestion': 'السؤال',
      'quizNext': 'التالي',
      'quizSubmit': 'عرض النتيجة',
      'quizScore': 'تقييمك',
      'quizPassed': 'اجتزت الاختبار! تم فتح الدرس التالي.',
      'quizFailed': 'تحتاج إلى ٨٠٪ على الأقل لإكمال الدرس وفتحه.',
      'quizRetry': 'إعادة المحاولة',
      'quizContinue': 'متابعة',
      'quizNeeded': 'شاهدت الدرس · الاختبار مطلوب',
      'takeQuiz': 'ابدأ اختبار الدرس',
      'lessonPlayer': 'مشغل الدرس',
      'lessonPlayerSubtitle': 'تابع الدرس من حيث توقفت',
      'minutesWatched': 'دقيقة مشاهدة',
      'preparingVideo': 'جاري تجهيز الفيديو...',
      'fullScreen': 'ملء الشاشة',
      'exitFullScreen': 'الخروج من ملء الشاشة',
      'continueWatching': 'كمّل المشاهدة',
      'nextLesson': 'الدرس التالي',
      'coverageHint': 'الأجزاء الملوّنة هي اللي شفتها فعلاً',
      'lessonDone': 'أحسنت! خلّصت الدرس',
      'startWatching': 'ابدأ المشاهدة',
      'currentLesson': 'الحالي',
      'quizReady': 'جاهز للاختبار',
      'resumeLabel': 'هتكمّل من',
      'minutesShort': 'د',
      'watchedOf': 'شاهدت {a} من {b} دقيقة',
      'lessonsDone': '{a} من {b} درس',
    },
    'en': {
      'title': 'My courses',
      'subtitle': 'Choose a level and continue learning German',
      'addCourse': 'Add a new course',
      'refresh': 'Refresh playlists',
      'loading': 'Loading lessons...',
      'progress': 'Your progress',
      'hours': 'hours',
      'lesson': 'lesson',
      'lessons': 'lessons',
      'completed': 'Completed',
      'locked': 'Locked',
      'noLessons': 'No video lessons are available for this level yet.',
      'openSource': 'Open level content',
      'dwSource': 'DW Nicos Weg',
      'vhsSource': 'VHS Lernportal',
      'addTitle': 'Add a new course',
      'addSubtitle': 'Add a playlist or video to start learning',
      'courseName': 'Course name',
      'courseNameHint': 'e.g. German for beginners',
      'youtubeUrl': 'YouTube URL',
      'youtubeUrlHint': 'Playlist, video, or channel URL',
      'youtubeHint':
          'Paste any course link (playlist, video, or channel) and we will auto-detect, organize, and track it.',
      'importing': 'Analyzing and organizing lessons...',
      'analyzeLink': 'Analyze & Organize Link',
      'analyzingLink': 'Analyzing course structure...',
      'pasteLink': 'Paste',
      'smartSplitTitle': 'Smart stage & level split',
      'smartSplitHint': 'Group lessons into progressive levels automatically',
      'courseNameOptional': 'Course name (optional — auto-detected)',
      'previewStages': 'Suggested structure:',
      'deleteCourse': 'Delete course',
      'deleteCourseConfirm': 'Delete this custom course? Your progress for it will be removed.',
      'courseDeleted': 'Course deleted.',
      'reminderSetTitle': 'Course Study Reminder',
      'reminderSetSubtitle': 'Choose your preferred time and we will remind you to study this course.',
      'reminderPickTime': 'Notification time',
      'reminderDaily': 'Daily at this time',
      'reminderEvery2Days': 'Every 2 days',
      'reminderWeekly': 'Weekly',
      'reminderCustomMinutes': 'Every X minutes',
      'reminderSave': 'Save reminder',
      'reminderDisable': 'Turn off reminder',
      'reminderSendNow': 'Send notification now',
      'reminderSavedToast': 'Course reminder scheduled!',
      'reminderDisabledToast': 'Course reminder turned off.',
      'reminderSentNowToast': 'Study reminder sent!',
      'reminderPermissionDenied': 'Allow notifications to enable course reminders.',
      'reminderActive': 'Reminder',
      'builtInCore': 'Core',
      'cancel': 'Cancel',
      'save': 'Add course',
      'error': 'Could not complete the request. Check the URL and connection.',
      'level': 'Level',
      'hoursDone': 'completed',
      'hoursTotal': 'of',
      'sourceUnavailable': 'Could not open the link.',
      'quizTitle': 'Lesson quiz',
      'quizQuestion': 'Question',
      'quizNext': 'Next',
      'quizSubmit': 'See result',
      'quizScore': 'Your score',
      'quizPassed': 'Quiz passed! The next lesson is unlocked.',
      'quizFailed': 'Score at least 80% to complete and unlock the lesson.',
      'quizRetry': 'Try again',
      'quizContinue': 'Continue',
      'quizNeeded': 'Watched · quiz required',
      'takeQuiz': 'Take lesson quiz',
      'lessonPlayer': 'Lesson player',
      'lessonPlayerSubtitle': 'Continue where you left off',
      'minutesWatched': 'minutes watched',
      'preparingVideo': 'Preparing video...',
      'fullScreen': 'Full screen',
      'exitFullScreen': 'Exit full screen',
      'continueWatching': 'Continue watching',
      'nextLesson': 'Next lesson',
      'coverageHint': 'Colored parts are what you actually watched',
      'lessonDone': 'Great job! Lesson complete',
      'startWatching': 'Start watching',
      'currentLesson': 'Current',
      'quizReady': 'Ready for the quiz',
      'resumeLabel': 'Resumes at',
      'minutesShort': 'm',
      'watchedOf': 'Watched {a} of {b} min',
      'lessonsDone': '{a} of {b} lessons',
    },
    'de': {
      'title': 'Meine Kurse',
      'subtitle': 'Wähle ein Niveau und lerne weiter Deutsch',
      'addCourse': 'Neuen Kurs hinzufügen',
      'refresh': 'Playlists aktualisieren',
      'loading': 'Lektionen werden geladen...',
      'progress': 'Dein Fortschritt',
      'hours': 'Stunden',
      'lesson': 'Lektion',
      'lessons': 'Lektionen',
      'completed': 'Abgeschlossen',
      'locked': 'Gesperrt',
      'noLessons': 'Für dieses Niveau sind noch keine Videos verfügbar.',
      'openSource': 'Inhalte öffnen',
      'dwSource': 'DW Nicos Weg',
      'vhsSource': 'VHS Lernportal',
      'addTitle': 'Neuen Kurs hinzufügen',
      'addSubtitle': 'Playlist oder Video hinzufügen und loslernen',
      'courseName': 'Kursname',
      'courseNameHint': 'z. B. Deutsch für Anfänger',
      'youtubeUrl': 'YouTube-URL',
      'youtubeUrlHint': 'Playlist-, Video- oder Kanal-URL',
      'youtubeHint':
          'Füge einen beliebigen Kurslink ein – Lektionen werden automatisch erkannt, sortiert und verfolgt.',
      'importing': 'Lektionen werden analysiert und sortiert...',
      'analyzeLink': 'Link analysieren',
      'analyzingLink': 'Kursstruktur wird erkannt...',
      'pasteLink': 'Einfügen',
      'smartSplitTitle': 'Intelligente Stufen-Aufteilung',
      'smartSplitHint': 'Lektionen automatisch in Etappen gliedern',
      'courseNameOptional': 'Kursname (optional – automatisch erkannt)',
      'previewStages': 'Vorgeschlagene Struktur:',
      'deleteCourse': 'Kurs löschen',
      'deleteCourseConfirm': 'Diesen eigenen Kurs löschen? Dein Fortschritt wird entfernt.',
      'courseDeleted': 'Kurs gelöscht.',
      'reminderSetTitle': 'Kurs-Lernerinnerung',
      'reminderSetSubtitle': 'Wähle deine Wunschzeit für regelmäßige Erinnerungen.',
      'reminderPickTime': 'Benachrichtigungszeit',
      'reminderDaily': 'Täglich um diese Zeit',
      'reminderEvery2Days': 'Alle 2 Tage',
      'reminderWeekly': 'Wöchentlich',
      'reminderCustomMinutes': 'Alle X Minuten',
      'reminderSave': 'Erinnerung speichern',
      'reminderDisable': 'Erinnerung aus',
      'reminderSendNow': 'Jetzt erinnern',
      'reminderSavedToast': 'Kurserinnerung geplant!',
      'reminderDisabledToast': 'Kurserinnerung deaktiviert.',
      'reminderSentNowToast': 'Lernerinnerung gesendet!',
      'reminderPermissionDenied': 'Erlaube Benachrichtigungen für Kurserinnerungen.',
      'reminderActive': 'Erinnerung',
      'builtInCore': 'Basis',
      'cancel': 'Abbrechen',
      'save': 'Kurs hinzufügen',
      'error': 'Anfrage fehlgeschlagen. Prüfe URL und Internetverbindung.',
      'level': 'Niveau',
      'hoursDone': 'abgeschlossen',
      'hoursTotal': 'von',
      'sourceUnavailable': 'Link konnte nicht geöffnet werden.',
      'quizTitle': 'Lektionstest',
      'quizQuestion': 'Frage',
      'quizNext': 'Weiter',
      'quizSubmit': 'Ergebnis anzeigen',
      'quizScore': 'Dein Ergebnis',
      'quizPassed': 'Test bestanden! Die nächste Lektion ist freigeschaltet.',
      'quizFailed': 'Zum Abschluss brauchst du mindestens 80 Prozent.',
      'quizRetry': 'Noch einmal',
      'quizContinue': 'Weiter',
      'quizNeeded': 'Angesehen · Test erforderlich',
      'takeQuiz': 'Lektionstest starten',
      'lessonPlayer': 'Lektionsplayer',
      'lessonPlayerSubtitle': 'Setze dort fort, wo du aufgehört hast',
      'minutesWatched': 'Minuten angesehen',
      'preparingVideo': 'Video wird vorbereitet...',
      'fullScreen': 'Vollbild',
      'exitFullScreen': 'Vollbild beenden',
      'continueWatching': 'Weiterschauen',
      'nextLesson': 'Nächste Lektion',
      'coverageHint': 'Farbige Teile hast du wirklich gesehen',
      'lessonDone': 'Super! Lektion abgeschlossen',
      'startWatching': 'Jetzt ansehen',
      'currentLesson': 'Aktuell',
      'quizReady': 'Bereit für den Test',
      'resumeLabel': 'Weiter bei',
      'minutesShort': 'Min.',
      'watchedOf': '{a} von {b} Min. gesehen',
      'lessonsDone': '{a} von {b} Lektionen',
    },
  };
}
