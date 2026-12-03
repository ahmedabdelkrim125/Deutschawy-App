class WordCategory {
  const WordCategory({
    required this.key,
    required this.emoji,
    required this.ar,
    required this.en,
    required this.de,
  });

  final String key;
  final String emoji;
  final String ar;
  final String en;
  final String de;

  String name(String code) => switch (code) {
    'ar' => ar,
    'de' => de,
    _ => en,
  };

  static const List<WordCategory> all = [
    WordCategory(
      key: 'basics',
      emoji: '👋',
      ar: 'أساسيات وتحيات',
      en: 'Basics & greetings',
      de: 'Grundlagen',
    ),
    WordCategory(
      key: 'numbers',
      emoji: '🔢',
      ar: 'الأرقام',
      en: 'Numbers',
      de: 'Zahlen',
    ),
    WordCategory(
      key: 'time',
      emoji: '⏰',
      ar: 'الوقت والتواريخ',
      en: 'Time & dates',
      de: 'Zeit',
    ),
    WordCategory(
      key: 'colors',
      emoji: '🎨',
      ar: 'الألوان',
      en: 'Colors',
      de: 'Farben',
    ),
    WordCategory(
      key: 'family',
      emoji: '👨‍👩‍👧',
      ar: 'العائلة',
      en: 'Family',
      de: 'Familie',
    ),
    WordCategory(
      key: 'food',
      emoji: '🍽️',
      ar: 'الأكل',
      en: 'Food',
      de: 'Essen',
    ),
    WordCategory(
      key: 'drinks',
      emoji: '☕',
      ar: 'المشروبات',
      en: 'Drinks',
      de: 'Getränke',
    ),
    WordCategory(
      key: 'fruitveg',
      emoji: '🍎',
      ar: 'فواكه وخضار',
      en: 'Fruit & vegetables',
      de: 'Obst & Gemüse',
    ),
    WordCategory(
      key: 'home',
      emoji: '🏠',
      ar: 'البيت',
      en: 'Home',
      de: 'Wohnen',
    ),
    WordCategory(
      key: 'body',
      emoji: '🧍',
      ar: 'الجسم',
      en: 'Body',
      de: 'Körper',
    ),
    WordCategory(
      key: 'clothes',
      emoji: '👕',
      ar: 'الملابس',
      en: 'Clothes',
      de: 'Kleidung',
    ),
    WordCategory(
      key: 'city',
      emoji: '🏙️',
      ar: 'المدينة والأماكن',
      en: 'City & places',
      de: 'Stadt',
    ),
    WordCategory(
      key: 'transport',
      emoji: '🚌',
      ar: 'المواصلات',
      en: 'Transport',
      de: 'Verkehr',
    ),
    WordCategory(
      key: 'travel',
      emoji: '✈️',
      ar: 'السفر',
      en: 'Travel',
      de: 'Reisen',
    ),
    WordCategory(
      key: 'jobs',
      emoji: '💼',
      ar: 'الشغل والمهن',
      en: 'Work & jobs',
      de: 'Beruf',
    ),
    WordCategory(
      key: 'school',
      emoji: '🎓',
      ar: 'الدراسة واللغة',
      en: 'School & language',
      de: 'Schule',
    ),
    WordCategory(
      key: 'health',
      emoji: '🩺',
      ar: 'الصحة',
      en: 'Health',
      de: 'Gesundheit',
    ),
    WordCategory(
      key: 'nature',
      emoji: '🌦️',
      ar: 'الطبيعة والطقس',
      en: 'Nature & weather',
      de: 'Natur & Wetter',
    ),
    WordCategory(
      key: 'animals',
      emoji: '🐪',
      ar: 'الحيوانات',
      en: 'Animals',
      de: 'Tiere',
    ),
    WordCategory(
      key: 'verbs',
      emoji: '🏃',
      ar: 'أفعال أساسية',
      en: 'Essential verbs',
      de: 'Verben',
    ),
    WordCategory(
      key: 'adjectives',
      emoji: '✨',
      ar: 'صفات',
      en: 'Adjectives',
      de: 'Adjektive',
    ),
    WordCategory(
      key: 'objects',
      emoji: '📱',
      ar: 'أشياء وتكنولوجيا',
      en: 'Things & tech',
      de: 'Dinge & Technik',
    ),
    WordCategory(
      key: 'feelings',
      emoji: '😊',
      ar: 'المشاعر',
      en: 'Feelings',
      de: 'Gefühle',
    ),
    WordCategory(
      key: 'shopping',
      emoji: '🛍️',
      ar: 'التسوق',
      en: 'Shopping',
      de: 'Einkaufen',
    ),
    WordCategory(
      key: 'hobbies',
      emoji: '⚽',
      ar: 'الهوايات',
      en: 'Hobbies',
      de: 'Freizeit',
    ),
    WordCategory(
      key: 'grammar',
      emoji: '🔗',
      ar: 'حروف وكلمات ربط',
      en: 'Little words',
      de: 'Kleine Wörter',
    ),
  ];

  static WordCategory? byKey(String key) {
    for (final category in all) {
      if (category.key == key) return category;
    }
    return null;
  }
}
