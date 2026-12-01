import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/models/opportunity_filters.dart';
import '../data/models/opportunity_model.dart';
import '../data/repo/opportunities_repo.dart';
import 'opportunities_state.dart';

class OpportunitiesCubit extends Cubit<OpportunitiesState> {
  OpportunitiesCubit(this._repo) : super(const OpportunitiesState());

  final OpportunitiesRepo _repo;
  int _request = 0;

  Future<void> load() async {
    final current = state;
    final id = ++_request;
    emit(
      current.copyWith(status: OpportunitiesStatus.loading, staleCache: false),
    );

    try {
      final List<OpportunityModel> items;
      if (current.kind == OpportunityKind.ausbildung) {
        final text = current.query.trim();
        items = await _repo.fetchAusbildung(
          keyword: text.isNotEmpty ? text : current.ausbildungField.keyword,
          withinDays: current.withinDays,
        );
      } else {
        items = await _repo.fetchRemote(
          field: current.remoteField,
          withinDays: current.withinDays,
          egyptOnly: current.egyptOnly,
        );
      }
      if (isClosed || id != _request) return;
      emit(
        state.copyWith(
          status: OpportunitiesStatus.success,
          items: items,
          staleCache: _repo.lastResponseWasStale,
        ),
      );
    } catch (_) {
      if (isClosed || id != _request) return;
      emit(
        state.copyWith(status: OpportunitiesStatus.failure, items: const []),
      );
    }
  }

  void setKind(OpportunityKind kind) {
    if (kind == state.kind) return;
    emit(state.copyWith(kind: kind));
    load();
  }

  void setAusbildungField(AusbildungField field) {
    emit(state.copyWith(ausbildungField: field, query: ''));
    load();
  }

  void setRemoteField(RemoteField field) {
    if (field == state.remoteField) return;
    emit(state.copyWith(remoteField: field));
    load();
  }

  void setWithinDays(int days) {
    if (days == state.withinDays) return;
    emit(state.copyWith(withinDays: days));
    load();
  }

  void setEgyptOnly(bool value) {
    emit(state.copyWith(egyptOnly: value));
    load();
  }

  void search(String text) {
    emit(
      state.copyWith(query: text.trim(), ausbildungField: AusbildungField.all),
    );
    load();
  }

  @override
  Future<void> close() {
    _repo.close();
    return super.close();
  }
}
