import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:deutschawy/feat/home/data/models/home_data.dart';
import 'package:deutschawy/feat/home/data/repo/home_repo.dart';
import 'package:deutschawy/feat/home/logic/home_cubit.dart';

void main() {
  test(
    'vocabulary count syncing during home load is persisted without study time',
    () async {
      final loadCompleter = Completer<HomeData>();
      final repo = _MemoryHomeRepo(loadCompleter);
      final cubit = HomeCubit(repo);

      final loading = cubit.load();
      await cubit.syncSavedVocabularyCount(10);
      loadCompleter.complete(const HomeData());
      await loading;

      expect(cubit.state.data.savedVocabularyCount, 10);
      expect(cubit.state.data.badges, contains('scholar'));
      expect(cubit.state.data.lastActive, isEmpty);
      expect(cubit.state.data.streak, 0);
      expect(repo.saved?.savedVocabularyCount, 10);
      await cubit.close();
    },
  );
}

class _MemoryHomeRepo extends HomeRepo {
  _MemoryHomeRepo(this.loadCompleter);

  final Completer<HomeData> loadCompleter;
  HomeData? saved;

  @override
  Future<HomeData> load() => loadCompleter.future;

  @override
  Future<void> save(HomeData data) async {
    saved = data;
  }
}
