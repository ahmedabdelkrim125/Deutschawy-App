enum OpportunityKind { ausbildung, remote }

class OpportunityModel {
  const OpportunityModel({
    required this.id,
    required this.title,
    required this.company,
    required this.location,
    required this.url,
    required this.kind,
    this.publishedAt,
    this.startDate,
    this.tags = const [],
  });

  final String id;
  final String title;
  final String company;
  final String location;
  final String url;
  final OpportunityKind kind;
  final DateTime? publishedAt;
  final DateTime? startDate;
  final List<String> tags;

  int? daysAgo(DateTime now) {
    final date = publishedAt;
    if (date == null) return null;
    final today = DateTime(now.year, now.month, now.day);
    final published = DateTime(date.year, date.month, date.day);
    final days = today.difference(published).inDays;
    return days < 0 ? 0 : days;
  }
}
