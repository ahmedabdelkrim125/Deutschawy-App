import '../data/models/home_data.dart';

class HomeState {
  const HomeState({
    this.loaded = false,
    this.data = const HomeData(),
    this.celebrate,
  });

  final bool loaded;
  final HomeData data;

  /// Id of a badge that was just unlocked (UI shows a message once).
  final String? celebrate;

  HomeState copyWith({
    bool? loaded,
    HomeData? data,
    String? celebrate,
    bool clearCelebrate = false,
  }) {
    return HomeState(
      loaded: loaded ?? this.loaded,
      data: data ?? this.data,
      celebrate: clearCelebrate ? null : (celebrate ?? this.celebrate),
    );
  }
}
