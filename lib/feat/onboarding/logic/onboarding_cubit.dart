import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/storage/app_prefs.dart';
import '../data/models/onboarding_item.dart';
import '../data/repo/onboarding_repo.dart';

class OnboardingCubit extends Cubit<int> {
  OnboardingCubit(this._repo, this._prefs) : super(0);

  final OnboardingRepo _repo;
  final AppPrefs _prefs;

  List<OnboardingItem> get items => _repo.items;

  int get count => _repo.items.length;

  bool get isLast => state == count - 1;

  void onPageChanged(int index) => emit(index);

  Future<void> complete() => _prefs.markOnboardingDone();
}
