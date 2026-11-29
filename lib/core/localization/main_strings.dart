import 'app_strings.dart';

extension MainStrings on AppStrings {
  String _m(String key) => _mainValues[code]?[key] ?? _mainValues['en']![key]!;

  String get tabHome => _m('tabHome');
  String get tabCourses => _m('tabCourses');
  String get tabWords => _m('tabWords');
  String get tabOpportunities => _m('tabOpportunities');
  String get comingSoon => _m('comingSoon');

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
    'comingSoon': 'هتتضاف قريب',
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
  },
  'en': {
    'tabHome': 'Home',
    'tabCourses': 'Courses',
    'tabWords': 'Words',
    'tabOpportunities': 'Jobs',
    'comingSoon': 'Coming soon',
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
  },
  'de': {
    'tabHome': 'Start',
    'tabCourses': 'Kurse',
    'tabWords': 'Wörter',
    'tabOpportunities': 'Chancen',
    'comingSoon': 'Kommt bald',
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
  },
};
