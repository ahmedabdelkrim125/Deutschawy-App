enum AusbildungField {
  all(null),
  nursing('Pflege'),
  it('Fachinformatiker'),
  hotel('Hotelfachmann'),
  electric('Elektroniker'),
  business('Kaufmann'),
  logistics('Logistik');

  const AusbildungField(this.keyword);

  final String? keyword;
}

enum RemoteField { callCenter, translation, german }

class OpportunityFilters {
  OpportunityFilters._();

  static const List<int> withinDaysOptions = [7, 30, 100];
}
