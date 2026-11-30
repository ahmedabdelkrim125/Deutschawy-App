class VocabWord {
  const VocabWord({
    required this.id,
    required this.article,
    required this.de,
    required this.ar,
    required this.en,
    required this.example,
  });

  final String id;
  final String article;
  final String de;
  final String ar;
  final String en;
  final String example;

  String get full => article.isEmpty ? de : '$article $de';

  String meaning(String code) => code == 'ar' ? ar : en;

  static const List<VocabWord> all = [
    VocabWord(
      id: 'haus',
      article: 'das',
      de: 'Haus',
      ar: 'البيت',
      en: 'the house',
      example: 'Das Haus ist groß.',
    ),
    VocabWord(
      id: 'buch',
      article: 'das',
      de: 'Buch',
      ar: 'الكتاب',
      en: 'the book',
      example: 'Ich lese ein Buch.',
    ),
    VocabWord(
      id: 'wasser',
      article: 'das',
      de: 'Wasser',
      ar: 'المياه',
      en: 'the water',
      example: 'Ich trinke Wasser.',
    ),
    VocabWord(
      id: 'freund',
      article: 'der',
      de: 'Freund',
      ar: 'الصاحب',
      en: 'the friend',
      example: 'Mein Freund kommt heute.',
    ),
    VocabWord(
      id: 'tisch',
      article: 'der',
      de: 'Tisch',
      ar: 'الترابيزة',
      en: 'the table',
      example: 'Der Tisch ist neu.',
    ),
    VocabWord(
      id: 'schule',
      article: 'die',
      de: 'Schule',
      ar: 'المدرسة',
      en: 'the school',
      example: 'Die Schule beginnt um acht.',
    ),
    VocabWord(
      id: 'arbeit',
      article: 'die',
      de: 'Arbeit',
      ar: 'الشغل',
      en: 'the work',
      example: 'Die Arbeit macht Spaß.',
    ),
    VocabWord(
      id: 'stadt',
      article: 'die',
      de: 'Stadt',
      ar: 'المدينة',
      en: 'the city',
      example: 'Berlin ist eine große Stadt.',
    ),
    VocabWord(
      id: 'zeit',
      article: 'die',
      de: 'Zeit',
      ar: 'الوقت',
      en: 'the time',
      example: 'Ich habe keine Zeit.',
    ),
    VocabWord(
      id: 'brot',
      article: 'das',
      de: 'Brot',
      ar: 'العيش',
      en: 'the bread',
      example: 'Das Brot ist frisch.',
    ),
    VocabWord(
      id: 'auto',
      article: 'das',
      de: 'Auto',
      ar: 'العربية',
      en: 'the car',
      example: 'Das Auto ist schnell.',
    ),
    VocabWord(
      id: 'kind',
      article: 'das',
      de: 'Kind',
      ar: 'الطفل',
      en: 'the child',
      example: 'Das Kind spielt.',
    ),
    VocabWord(
      id: 'mann',
      article: 'der',
      de: 'Mann',
      ar: 'الراجل',
      en: 'the man',
      example: 'Der Mann arbeitet.',
    ),
    VocabWord(
      id: 'frau',
      article: 'die',
      de: 'Frau',
      ar: 'الست',
      en: 'the woman',
      example: 'Die Frau liest.',
    ),
    VocabWord(
      id: 'essen',
      article: 'das',
      de: 'Essen',
      ar: 'الأكل',
      en: 'the food',
      example: 'Das Essen ist lecker.',
    ),
    VocabWord(
      id: 'strasse',
      article: 'die',
      de: 'Straße',
      ar: 'الشارع',
      en: 'the street',
      example: 'Die Straße ist lang.',
    ),
    VocabWord(
      id: 'name',
      article: 'der',
      de: 'Name',
      ar: 'الاسم',
      en: 'the name',
      example: 'Mein Name ist Ahmed.',
    ),
    VocabWord(
      id: 'tag',
      article: 'der',
      de: 'Tag',
      ar: 'اليوم',
      en: 'the day',
      example: 'Guten Tag!',
    ),
    VocabWord(
      id: 'woche',
      article: 'die',
      de: 'Woche',
      ar: 'الأسبوع',
      en: 'the week',
      example: 'Die Woche hat sieben Tage.',
    ),
    VocabWord(
      id: 'geld',
      article: 'das',
      de: 'Geld',
      ar: 'الفلوس',
      en: 'the money',
      example: 'Ich brauche Geld.',
    ),
  ];
}
