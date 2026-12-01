import '../data/models/opportunity_filters.dart';
import '../data/models/opportunity_model.dart';

enum OpportunitiesStatus { loading, success, failure }

class OpportunitiesState {
  const OpportunitiesState({
    this.kind = OpportunityKind.ausbildung,
    this.ausbildungField = AusbildungField.all,
    this.remoteField = RemoteField.callCenter,
    this.withinDays = 30,
    this.egyptOnly = true,
    this.query = '',
    this.status = OpportunitiesStatus.loading,
    this.items = const [],
    this.staleCache = false,
  });

  final OpportunityKind kind;
  final AusbildungField ausbildungField;
  final RemoteField remoteField;
  final int withinDays;
  final bool egyptOnly;
  final String query;
  final OpportunitiesStatus status;
  final List<OpportunityModel> items;
  final bool staleCache;

  OpportunitiesState copyWith({
    OpportunityKind? kind,
    AusbildungField? ausbildungField,
    RemoteField? remoteField,
    int? withinDays,
    bool? egyptOnly,
    String? query,
    OpportunitiesStatus? status,
    List<OpportunityModel>? items,
    bool? staleCache,
  }) {
    return OpportunitiesState(
      kind: kind ?? this.kind,
      ausbildungField: ausbildungField ?? this.ausbildungField,
      remoteField: remoteField ?? this.remoteField,
      withinDays: withinDays ?? this.withinDays,
      egyptOnly: egyptOnly ?? this.egyptOnly,
      query: query ?? this.query,
      status: status ?? this.status,
      items: items ?? this.items,
      staleCache: staleCache ?? this.staleCache,
    );
  }
}
