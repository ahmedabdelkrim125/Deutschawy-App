class WordCard {
  const WordCard({
    required this.id,
    required this.german,
    required this.arabic,
    required this.category,
  });

  factory WordCard.fromJson(Map<String, dynamic> json) {
    return WordCard(
      id: json['id'] as String,
      german: json['de'] as String,
      arabic: json['ar'] as String,
      category: json['c'] as String,
    );
  }

  static const Set<String> _articles = {'der', 'die', 'das'};

  final String id;
  final String german;
  final String arabic;
  final String category;

  String? get article {
    final space = german.indexOf(' ');
    if (space <= 0) return null;
    final first = german.substring(0, space);
    return _articles.contains(first) ? first : null;
  }

  bool get isNoun => article != null;

  String get bare {
    final art = article;
    return art == null ? german : german.substring(art.length + 1);
  }

  int get letterCount => german.replaceAll(' ', '').length;
}
