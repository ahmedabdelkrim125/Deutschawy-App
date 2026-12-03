import 'app_strings.dart';

extension HomeStrings on AppStrings {
  String _h(String key) => _homeValues[code]?[key] ?? _homeValues['en']![key]!;

  /// Digits follow the language: Arabic-Indic for `ar`, Latin otherwise.
  String n(Object value) {
    final text = value.toString();
    if (code != 'ar') return text;
    const latin = '0123456789.';
    const arabic = '٠١٢٣٤٥٦٧٨٩٫';
    return text.split('').map((c) {
      final i = latin.indexOf(c);
      return i == -1 ? c : arabic[i];
    }).join();
  }

  String hours(double value) {
    final text = value == value.roundToDouble()
        ? value.toInt().toString()
        : value.toStringAsFixed(1);
    return n(text);
  }

  String pct(int value) => code == 'ar' ? '${n(value)}٪' : '$value%';

  String get defaultName => _h('defaultName');
  String get greetSub => _h('greetSub');
  String greeting(String name) => _h('greeting').replaceAll('{name}', name);
  String get nameDialogTitle => _h('nameDialogTitle');
  String get nameHint => _h('nameHint');

  String get statStreak => _h('statStreak');
  String get statWeekHours => _h('statWeekHours');
  String get statBadges => _h('statBadges');

  String get continueFrom => _h('continueFrom');
  String get continueLecture => _h('continueLecture');
  String get noCourseTitle => _h('noCourseTitle');
  String get noCourseSub => _h('noCourseSub');
  String get allCoursesDone => _h('allCoursesDone');
  String get loadingCourses => _h('loadingCourses');
  String get viewCourses => _h('viewCourses');
  String courseProgressSummary(int done, int total, int percent) =>
      _h('courseProgressSummary')
          .replaceAll('{d}', n(done))
          .replaceAll('{t}', n(total))
          .replaceAll('{p}', pct(percent));
  String nextLecture(int number, int minutes) => _h(
    'nextLecture',
  ).replaceAll('{n}', n(number)).replaceAll('{m}', n(minutes));
  String progressLine(int percent, double hoursLeft) => _h(
    'progressLine',
  ).replaceAll('{p}', n(percent)).replaceAll('{h}', hours(hoursLeft));

  String get planTitle => _h('planTitle');
  String planCount(int done, int total) =>
      _h('planCount').replaceAll('{d}', n(done)).replaceAll('{t}', n(total));
  String taskReview(int count) => _h('taskReview').replaceAll('{c}', n(count));
  String taskLecture(int minutes) =>
      _h('taskLecture').replaceAll('{m}', n(minutes));
  String get taskQuiz => _h('taskQuiz');
  String get planAllDone => _h('planAllDone');
  String get taskDoneHint => _h('taskDoneHint');

  String get myCourses => _h('myCourses');
  String get addCourse => _h('addCourse');
  String get noCourses => _h('noCourses');
  String courseLine(int done, int total, double hoursLeft) => _h('courseLine')
      .replaceAll('{d}', n(done))
      .replaceAll('{t}', n(total))
      .replaceAll('{h}', hours(hoursLeft));

  String get addCourseTitle => _h('addCourseTitle');
  String get courseName => _h('courseName');
  String get courseNameHint => _h('courseNameHint');
  String get kindCourse => _h('kindCourse');
  String get kindYoutube => _h('kindYoutube');
  String get lecturesCount => _h('lecturesCount');
  String get totalHours => _h('totalHours');
  String get save => _h('save');
  String get invalidNumber => _h('invalidNumber');
  String get courseAdded => _h('courseAdded');

  String get markLecture => _h('markLecture');
  String get undoLecture => _h('undoLecture');
  String get deleteCourse => _h('deleteCourse');
  String get deleteConfirm => _h('deleteConfirm');
  String get cancel => _h('cancel');
  String get delete => _h('delete');
  String get courseFinished => _h('courseFinished');

  String lectureTitle(int number) =>
      _h('lectureTitle').replaceAll('{n}', n(number));
  String get studyMinutes => _h('studyMinutes');
  String minutesUnit(int minutes) =>
      _h('minutesUnit').replaceAll('{m}', n(minutes));
  String get finishLecture => _h('finishLecture');
  String get lectureSaved => _h('lectureSaved');

  String wordsToReview(int count) =>
      _h('wordsToReview').replaceAll('{c}', n(count));
  String get stillLearning => _h('stillLearning');
  String get iKnowIt => _h('iKnowIt');
  String get listen => _h('listen');
  String get ttsFailed => _h('ttsFailed');
  String get allWordsKnown => _h('allWordsKnown');
  String get startOver => _h('startOver');

  String get thisWeek => _h('thisWeek');
  String weekHours(double value) =>
      _h('weekHours').replaceAll('{h}', hours(value));
  String get noStudy => _h('noStudy');
  String dayMinutes(int minutes) =>
      _h('dayMinutes').replaceAll('{m}', n(minutes));
  List<String> get dayLetters => _h('dayLetters').split(',');

  String get goalToday => _h('goalToday');
  String get goalUnit => _h('goalUnit');
  String get goalLeftPre => _h('goalLeftPre');
  String get goalLeftPost => _h('goalLeftPost');
  String get goalReached => _h('goalReached');
  String get startSession => _h('startSession');
  String get sessionTitle => _h('sessionTitle');
  String get sessionSubtitle => _h('sessionSubtitle');
  String statStreakValue(int days) =>
      _h('statStreakValue').replaceAll('{n}', n(days));
  String statHoursValue(double value) =>
      _h('statHoursValue').replaceAll('{h}', hours(value));
  String get statWordsLabel => _h('statWordsLabel');
  String get remainingPre => _h('remainingPre');
  String get remainingHoursPost => _h('remainingHoursPost');
  String get remainingLecturesPost => _h('remainingLecturesPost');
  String get continueLearning => _h('continueLearning');
  String get lettersSub => _h('lettersSub');
  String get allLetters => _h('allLetters');
  String letterTitle(String letter) =>
      _h('letterTitle').replaceAll('{l}', letter);
  String get letterSub => _h('letterSub');

  String get lastBadge => _h('lastBadge');
  String get allBadges => _h('allBadges');
  String get noBadgesTitle => _h('noBadgesTitle');
  String get noBadgesHint => _h('noBadgesHint');
  String get badgeLocked => _h('badgeLocked');
  String badgeTitle(String id) => _h('badge_$id');
  String badgeDesc(String id) => _h('badgeDesc_$id');
  String badgeUnlocked(String id) =>
      _h('badgeUnlocked').replaceAll('{b}', badgeTitle(id));

  String get quizTitle => _h('quizTitle');
  String get quizQuestion => _h('quizQuestion');
  String get quizNext => _h('quizNext');
  String get quizFinish => _h('quizFinish');
  String get quizClose => _h('quizClose');
  String quizProgress(int i, int total) =>
      _h('quizProgress').replaceAll('{i}', n(i)).replaceAll('{t}', n(total));
  String quizResult(int score, int total) =>
      _h('quizResult').replaceAll('{s}', n(score)).replaceAll('{t}', n(total));

  String get streakQuestTitle => _h('streakQuestTitle');
  String get streakQuestSub => _h('streakQuestSub');
  String get streakBest => _h('streakBest');
  String get streakShields => _h('streakShields');
  String get streakWeekMap => _h('streakWeekMap');
  String get streakMilestones => _h('streakMilestones');
  String get streakKeepGoing => _h('streakKeepGoing');
  String get streakUnlocked => _h('streakUnlocked');
  String streakDaysTarget(int days) =>
      _h('streakDaysTarget').replaceAll('{d}', n(days));
  String get streakRankStarter => _h('streakRankStarter');
  String get streakRankWeek => _h('streakRankWeek');
  String get streakRankTwoWeeks => _h('streakRankTwoWeeks');
  String get streakRankMonth => _h('streakRankMonth');
  String get streakRankMaster => _h('streakRankMaster');
  String get streakRankEagle => _h('streakRankEagle');
}

const Map<String, Map<String, String>> _homeValues = {
  'ar': {
    'defaultName': 'صاحبي',
    'greetSub': 'جاهز نكمل رحلتك؟',
    'greeting': 'أهلاً يا {name}',
    'nameDialogTitle': 'اسمك إيه؟',
    'nameHint': 'اكتب اسمك',
    'statStreak': 'متتالية',
    'statWeekHours': 'هذا الأسبوع',
    'statBadges': 'ألقاب',
    'continueFrom': 'كمّل من حيث توقفت',
    'continueLecture': 'كمّل المحاضرة',
    'noCourseTitle': 'ابدأ أول كورس ليك',
    'noCourseSub': 'ضيف كورس عشان تتابع تقدمك وتسجل محاضراتك.',
    'allCoursesDone': 'خلصت كل كورساتك، عاش!',
    'nextLecture': 'الجاية: محاضرة {n} · {m} دقيقة',
    'progressLine': '{p}٪ · باقي {h} ساعة',
    'planTitle': 'خطتك اليوم',
    'planCount': '{d} من {t}',
    'taskReview': 'مراجعة {c} كلمات',
    'taskLecture': 'مشاهدة محاضرة · {m} دقيقة',
    'taskQuiz': 'اختبار سريع · ٥ أسئلة',
    'planAllDone': 'خلصت خطة النهارده، كمّل بنفس الحماس!',
    'taskDoneHint': 'المهمة دي خلصت النهارده',
    'myCourses': 'كورساتي',
    'addCourse': 'إضافة كورس',
    'noCourses': 'لسه مفيش كورسات، دوس على "إضافة كورس".',
    'courseLine': '{d} من {t} محاضرة · {h} ساعة باقية',
    'addCourseTitle': 'إضافة كورس',
    'courseName': 'اسم الكورس',
    'courseNameHint': 'مثال: كورس ألماني A1',
    'kindCourse': 'كورس',
    'kindYoutube': 'قناة يوتيوب',
    'lecturesCount': 'عدد المحاضرات',
    'totalHours': 'إجمالي الساعات',
    'save': 'حفظ',
    'invalidNumber': 'اكتب رقم صحيح أكبر من صفر',
    'courseAdded': 'اتضاف الكورس',
    'markLecture': 'خلصت محاضرة',
    'undoLecture': 'رجّع محاضرة',
    'deleteCourse': 'حذف الكورس',
    'deleteConfirm': 'متأكد إنك عايز تحذف الكورس ده؟',
    'cancel': 'إلغاء',
    'delete': 'حذف',
    'courseFinished': 'الكورس ده خلص',
    'lectureTitle': 'محاضرة {n}',
    'studyMinutes': 'قعدت قد إيه؟',
    'minutesUnit': '{m} دقيقة',
    'finishLecture': 'خلصت المحاضرة',
    'lectureSaved': 'اتسجلت المحاضرة',
    'wordsToReview': 'كلمات للمراجعة · {c} كلمة',
    'stillLearning': 'لسه بتعلمها',
    'iKnowIt': 'عارفها',
    'listen': 'اسمع النطق',
    'ttsFailed': 'النطق مش شغال على جهازك',
    'allWordsKnown': 'عرفت كل الكلمات، برافو!',
    'startOver': 'ابدأ من الأول',
    'thisWeek': 'الأسبوع ده',
    'weekHours': '{h} ساعة',
    'noStudy': 'مفيش مذاكرة',
    'dayMinutes': '{m} دقيقة',
    'dayLetters': 'س,ح,ن,ث,ر,خ,ج',
    'lastBadge': 'آخر لقب حصلت عليه',
    'allBadges': 'كل الألقاب',
    'noBadgesTitle': 'لسه معندكش ألقاب',
    'noBadgesHint': 'ضيف كورس وذاكر محاضرة وهتفتح أول لقب.',
    'badgeLocked': 'مقفول',
    'badge_starter': 'البداية',
    'badge_flame': 'الشعلة',
    'badge_falcon': 'الصقر',
    'badge_scholar': 'العالِم',
    'badgeDesc_starter': 'خلصت أول درس في كورس',
    'badgeDesc_flame': 'ذاكرت ٣ أيام ورا بعض',
    'badgeDesc_falcon': 'خلّصت ٥ محاضرات في أسبوع',
    'badgeDesc_scholar': 'حفظت ١٠ كلمات أو جمل',
    'badgeUnlocked': 'لقب جديد: {b}',
    'quizTitle': 'اختبار سريع',
    'quizQuestion': 'إيه معنى الكلمة دي؟',
    'quizNext': 'التالي',
    'quizFinish': 'إنهاء',
    'quizClose': 'تمام',
    'quizProgress': '{i} / {t}',
    'quizResult': 'جبت {s} من {t}',
    'goalToday': 'هدف اليوم',
    'goalUnit': 'دقيقة',
    'goalLeftPre': 'باقي',
    'goalLeftPost': 'دقيقة وتحقق هدفك',
    'goalReached': 'حققت هدفك النهارده، برافو!',
    'startSession': 'ابدأ جلسة مذاكرة',
    'sessionTitle': 'جلسة مذاكرة جديدة',
    'sessionSubtitle': 'خطوة صغيرة كل يوم تقرّبك من هدفك.',
    'statStreakValue': '{n} أيام',
    'statHoursValue': '{h} ساعات',
    'statWordsLabel': 'كلمة محفوظة',
    'loadingCourses': 'جاري تحميل كورساتك...',
    'viewCourses': 'عرض الكورسات',
    'courseProgressSummary': '{d} من {t} درس · {p} مكتمل',
    'remainingPre': 'متبقي',
    'remainingHoursPost': 'ساعات',
    'remainingLecturesPost': 'محاضرات',
    'continueLearning': 'متابعة التعلم',
    'lettersSub': 'تعلم الحروف والنطق',
    'allLetters': 'كل الحروف',
    'letterTitle': 'حرف {l}',
    'letterSub': 'صوت الحروف مع أمثلة بسيطة',
    'streakQuestTitle': 'تحدي الاستريك المستمر',
    'streakQuestSub': 'كل يوم تذاكر فيه بيولّع شعلة جديدة ويكسبك دروع حماية!',
    'streakBest': 'أطول استريك',
    'streakShields': 'دروع الحماية',
    'streakWeekMap': 'شعلات الأسبوع ده',
    'streakMilestones': 'خريطة الإنجازات والألقاب',
    'streakKeepGoing': 'كمّل مذاكرة دلوقتي',
    'streakUnlocked': 'مفتوح',
    'streakDaysTarget': '{d} أيام متتالية',
    'streakRankStarter': 'شعلة البداية',
    'streakRankWeek': 'محارب الأسبوع (+درع)',
    'streakRankTwoWeeks': 'نجم أسبوعين',
    'streakRankMonth': 'أسطورة الشهر (+درع)',
    'streakRankMaster': 'ماستر الألماني',
    'streakRankEagle': 'النسر الألماني',
  },
  'en': {
    'defaultName': 'friend',
    'greetSub': "Let's keep learning German today",
    'greeting': 'Welcome back, {name}',
    'nameDialogTitle': "What's your name?",
    'nameHint': 'Type your name',
    'statStreak': 'day streak',
    'statWeekHours': 'hours this week',
    'statBadges': 'badges',
    'continueFrom': 'Continue where you stopped',
    'continueLecture': 'Continue lecture',
    'noCourseTitle': 'Start your first course',
    'noCourseSub': 'Add a course to track progress and log lectures.',
    'allCoursesDone': 'You finished all your courses!',
    'nextLecture': 'Next: lecture {n} · {m} min',
    'progressLine': '{p}% · {h} h left',
    'planTitle': "Today's plan",
    'planCount': '{d} of {t}',
    'taskReview': 'Review {c} words',
    'taskLecture': 'Finish a lecture ({m} min)',
    'taskQuiz': 'Quick quiz, 5 questions',
    'planAllDone': "Today's plan is done. Keep it up!",
    'taskDoneHint': 'This task is already done today',
    'myCourses': 'My courses',
    'addCourse': 'Add course',
    'noCourses': 'No courses yet. Tap "Add course".',
    'courseLine': '{d} of {t} lectures · {h} h left',
    'addCourseTitle': 'Add a course',
    'courseName': 'Course name',
    'courseNameHint': 'e.g. German A1 course',
    'kindCourse': 'Course',
    'kindYoutube': 'YouTube channel',
    'lecturesCount': 'Number of lectures',
    'totalHours': 'Total hours',
    'save': 'Save',
    'invalidNumber': 'Enter a number greater than zero',
    'courseAdded': 'Course added',
    'markLecture': 'Finished a lecture',
    'undoLecture': 'Undo a lecture',
    'deleteCourse': 'Delete course',
    'deleteConfirm': 'Delete this course?',
    'cancel': 'Cancel',
    'delete': 'Delete',
    'courseFinished': 'This course is finished',
    'lectureTitle': 'Lecture {n}',
    'studyMinutes': 'How long did you study?',
    'minutesUnit': '{m} min',
    'finishLecture': 'Finish lecture',
    'lectureSaved': 'Lecture saved',
    'wordsToReview': 'Words to review · {c}',
    'stillLearning': 'Still learning',
    'iKnowIt': 'I know it',
    'listen': 'Listen',
    'ttsFailed': 'Speech is not available on this device',
    'allWordsKnown': 'You know all the words. Well done!',
    'startOver': 'Start over',
    'thisWeek': 'This week',
    'weekHours': '{h} h',
    'noStudy': 'No study',
    'dayMinutes': '{m} min',
    'dayLetters': 'Sat,Sun,Mon,Tue,Wed,Thu,Fri',
    'lastBadge': 'Latest badge',
    'allBadges': 'All badges',
    'noBadgesTitle': 'No badges yet',
    'noBadgesHint': 'Add a course and finish a lecture to unlock your first.',
    'badgeLocked': 'Locked',
    'badge_starter': 'Starter',
    'badge_flame': 'Flame',
    'badge_falcon': 'Falcon',
    'badge_scholar': 'Scholar',
    'badgeDesc_starter': 'Completed your first course lesson',
    'badgeDesc_flame': 'Studied 3 days in a row',
    'badgeDesc_falcon': 'Finished 5 lectures in a week',
    'badgeDesc_scholar': 'Saved 10 vocabulary entries',
    'badgeUnlocked': 'New badge: {b}',
    'quizTitle': 'Quick quiz',
    'quizQuestion': 'What does this word mean?',
    'quizNext': 'Next',
    'quizFinish': 'Finish',
    'quizClose': 'Done',
    'quizProgress': '{i} / {t}',
    'quizResult': 'You got {s} of {t}',
    'goalToday': "Today's goal",
    'goalUnit': 'min',
    'goalLeftPre': 'Only',
    'goalLeftPost': 'min left to hit your goal',
    'goalReached': 'Goal reached, well done!',
    'startSession': 'Start a study session',
    'sessionTitle': 'Start a study session',
    'sessionSubtitle': 'A little practice today moves you closer to your goal.',
    'statStreakValue': '{n} days',
    'statHoursValue': '{h} h',
    'statWordsLabel': 'saved words',
    'loadingCourses': 'Loading your courses...',
    'viewCourses': 'View courses',
    'courseProgressSummary': '{d} of {t} lessons · {p} complete',
    'remainingPre': 'Remaining',
    'remainingHoursPost': 'hours',
    'remainingLecturesPost': 'lectures',
    'continueLearning': 'Continue learning',
    'lettersSub': 'Learn letters and sounds',
    'allLetters': 'All letters',
    'letterTitle': 'Letter {l}',
    'letterSub': 'Letter sounds with simple examples',
    'streakQuestTitle': 'Streak Quest',
    'streakQuestSub': 'Study daily to ignite flames, earn shields, and climb ranks!',
    'streakBest': 'Best streak',
    'streakShields': 'Streak shields',
    'streakWeekMap': "This week's flames",
    'streakMilestones': 'Consistency Milestones',
    'streakKeepGoing': 'Keep studying now',
    'streakUnlocked': 'Unlocked',
    'streakDaysTarget': '{d} days in a row',
    'streakRankStarter': 'First Spark',
    'streakRankWeek': 'Week Warrior (+Shield)',
    'streakRankTwoWeeks': 'Fortnight Star',
    'streakRankMonth': 'Month Legend (+Shield)',
    'streakRankMaster': 'German Master',
    'streakRankEagle': 'German Eagle',
  },
  'de': {
    'defaultName': 'Freund',
    'greetSub': 'Weiter geht’s mit Deutsch',
    'greeting': 'Willkommen zurück, {name}',
    'nameDialogTitle': 'Wie heißt du?',
    'nameHint': 'Name eingeben',
    'statStreak': 'Tage in Folge',
    'statWeekHours': 'Std. diese Woche',
    'statBadges': 'Abzeichen',
    'continueFrom': 'Mach da weiter, wo du warst',
    'continueLecture': 'Lektion fortsetzen',
    'noCourseTitle': 'Starte deinen ersten Kurs',
    'noCourseSub': 'Füge einen Kurs hinzu, um Fortschritt zu verfolgen.',
    'allCoursesDone': 'Du hast alle Kurse abgeschlossen!',
    'nextLecture': 'Nächste: Lektion {n} · {m} Min.',
    'progressLine': '{p} % · noch {h} Std.',
    'planTitle': 'Heutiger Plan',
    'planCount': '{d} von {t}',
    'taskReview': '{c} Wörter wiederholen',
    'taskLecture': 'Eine Lektion beenden ({m} Min.)',
    'taskQuiz': 'Kurztest, 5 Fragen',
    'planAllDone': 'Plan für heute erledigt. Weiter so!',
    'taskDoneHint': 'Diese Aufgabe ist heute schon erledigt',
    'myCourses': 'Meine Kurse',
    'addCourse': 'Kurs hinzufügen',
    'noCourses': 'Noch keine Kurse. Tippe auf „Kurs hinzufügen“.',
    'courseLine': '{d} von {t} Lektionen · noch {h} Std.',
    'addCourseTitle': 'Kurs hinzufügen',
    'courseName': 'Kursname',
    'courseNameHint': 'z. B. Deutsch A1',
    'kindCourse': 'Kurs',
    'kindYoutube': 'YouTube-Kanal',
    'lecturesCount': 'Anzahl der Lektionen',
    'totalHours': 'Gesamtstunden',
    'save': 'Speichern',
    'invalidNumber': 'Gib eine Zahl größer als null ein',
    'courseAdded': 'Kurs hinzugefügt',
    'markLecture': 'Lektion erledigt',
    'undoLecture': 'Lektion zurücknehmen',
    'deleteCourse': 'Kurs löschen',
    'deleteConfirm': 'Diesen Kurs löschen?',
    'cancel': 'Abbrechen',
    'delete': 'Löschen',
    'courseFinished': 'Dieser Kurs ist abgeschlossen',
    'lectureTitle': 'Lektion {n}',
    'studyMinutes': 'Wie lange hast du gelernt?',
    'minutesUnit': '{m} Min.',
    'finishLecture': 'Lektion beenden',
    'lectureSaved': 'Lektion gespeichert',
    'wordsToReview': 'Wörter zur Wiederholung · {c}',
    'stillLearning': 'Noch am Lernen',
    'iKnowIt': 'Kenne ich',
    'listen': 'Anhören',
    'ttsFailed': 'Sprachausgabe ist auf diesem Gerät nicht verfügbar',
    'allWordsKnown': 'Du kennst alle Wörter. Super!',
    'startOver': 'Von vorn beginnen',
    'thisWeek': 'Diese Woche',
    'weekHours': '{h} Std.',
    'noStudy': 'Kein Lernen',
    'dayMinutes': '{m} Min.',
    'dayLetters': 'Sa,So,Mo,Di,Mi,Do,Fr',
    'lastBadge': 'Letztes Abzeichen',
    'allBadges': 'Alle Abzeichen',
    'noBadgesTitle': 'Noch keine Abzeichen',
    'noBadgesHint': 'Füge einen Kurs hinzu und beende eine Lektion.',
    'badgeLocked': 'Gesperrt',
    'badge_starter': 'Start',
    'badge_flame': 'Flamme',
    'badge_falcon': 'Falke',
    'badge_scholar': 'Gelehrter',
    'badgeDesc_starter': 'Erste Kurslektion abgeschlossen',
    'badgeDesc_flame': '3 Tage in Folge gelernt',
    'badgeDesc_falcon': '5 Lektionen in einer Woche',
    'badgeDesc_scholar': '10 Vokabeleinträge gespeichert',
    'badgeUnlocked': 'Neues Abzeichen: {b}',
    'quizTitle': 'Kurztest',
    'quizQuestion': 'Was bedeutet dieses Wort?',
    'quizNext': 'Weiter',
    'quizFinish': 'Beenden',
    'quizClose': 'Fertig',
    'quizProgress': '{i} / {t}',
    'quizResult': '{s} von {t} richtig',
    'goalToday': 'Tagesziel',
    'goalUnit': 'Min.',
    'goalLeftPre': 'Noch',
    'goalLeftPost': 'Min. bis zum Ziel',
    'goalReached': 'Ziel erreicht, super!',
    'startSession': 'Lernsitzung starten',
    'sessionTitle': 'Neue Lerneinheit',
    'sessionSubtitle': 'Ein wenig Übung heute bringt dich deinem Ziel näher.',
    'statStreakValue': '{n} Tage',
    'statHoursValue': '{h} Std.',
    'statWordsLabel': 'gespeicherte Wörter',
    'loadingCourses': 'Kurse werden geladen...',
    'viewCourses': 'Kurse ansehen',
    'courseProgressSummary': '{d} von {t} Lektionen · {p} abgeschlossen',
    'remainingPre': 'Noch',
    'remainingHoursPost': 'Std.',
    'remainingLecturesPost': 'Lektionen',
    'continueLearning': 'Weiterlernen',
    'lettersSub': 'Buchstaben und Aussprache lernen',
    'allLetters': 'Alle Buchstaben',
    'letterTitle': 'Buchstabe {l}',
    'letterSub': 'Laute mit einfachen Beispielen',
    'streakQuestTitle': 'Serien-Quest',
    'streakQuestSub': 'Lerne täglich für Flammen, Schutzschilde und neue Ränge!',
    'streakBest': 'Beste Serie',
    'streakShields': 'Schutzschilde',
    'streakWeekMap': 'Flammen dieser Woche',
    'streakMilestones': 'Meilensteine',
    'streakKeepGoing': 'Jetzt weiterlernen',
    'streakUnlocked': 'Freigeschaltet',
    'streakDaysTarget': '{d} Tage am Stück',
    'streakRankStarter': 'Erster Funke',
    'streakRankWeek': 'Wochenkrieger (+Schild)',
    'streakRankTwoWeeks': '14-Tage-Stern',
    'streakRankMonth': 'Monatslegende (+Schild)',
    'streakRankMaster': 'Deutsch-Meister',
    'streakRankEagle': 'Bundesadler',
  },
};
