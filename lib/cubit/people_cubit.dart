import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/people_api.dart';
import '../data/settings_store.dart';
import '../models/person.dart';

sealed class PeopleState {
  const PeopleState();
}

final class PeopleLoading extends PeopleState {
  const PeopleLoading();
}

final class PeopleError extends PeopleState {
  const PeopleError(this.message, {required this.seed});

  final String message;
  final String seed;
}

final class PeopleLoaded extends PeopleState {
  const PeopleLoaded(
    this.people, {
    required this.seed,
    required this.page,
    this.loadingMore = false,
  });

  final List<Person> people;
  final String seed;
  final int page;
  final bool loadingMore;
}

class PeopleCubit extends Cubit<PeopleState> {
  PeopleCubit(this._api, this._settingsStore)
      : super(const PeopleLoading());

  final PeopleApi _api;
  final SettingsStore _settingsStore;

  Future<void> load({String? seed}) async {
    final currentSeed = seed ?? await _settingsStore.getSeed();

    emit(const PeopleLoading());

    try {
      final settings = _settingsStore;
      final page = await _api.getPeople(
        seed: currentSeed,
        results: settings.pageSize,
        nats: settings.nationalities,
      );

      if (isClosed) return;

      emit(PeopleLoaded(
        page.people,
        seed: page.seed,
        page: page.page,
      ));
    } on ApiException catch (e) {
      if (!isClosed) {
        emit(PeopleError(e.message, seed: currentSeed));
      }
    }
  }

  Future<void> loadMore() async {
    final current = state;

    if (current is! PeopleLoaded || current.loadingMore) return;

    emit(PeopleLoaded(
      current.people,
      seed: current.seed,
      page: current.page,
      loadingMore: true,
    ));

    try {
      final next = await _api.getPeople(
        seed: current.seed,
        page: current.page + 1,
        results: _settingsStore.pageSize,
        nats: _settingsStore.nationalities,
      );

      if (isClosed) return;

      emit(PeopleLoaded(
        [...current.people, ...next.people],
        seed: current.seed,
        page: next.page,
      ));
    } on ApiException {
      if (!isClosed) {
        emit(PeopleLoaded(
          current.people,
          seed: current.seed,
          page: current.page,
        ));
      }
    }
  }

  Future<void> refresh() async {
    final newSeed = DateTime.now().millisecondsSinceEpoch.toString();
    await _settingsStore.setSeed(newSeed);
    await load(seed: newSeed);
  }
}