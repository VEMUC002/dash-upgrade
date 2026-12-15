import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:upgrade_fixture/src/city_store.dart';
import 'package:upgrade_fixture/src/models.dart';
import 'package:upgrade_fixture/src/weather_api.dart';

sealed class SearchEvent {}

class SearchRequested extends SearchEvent {
  SearchRequested(this.query);

  final String query;
}

class SavedCitiesRequested extends SearchEvent {}

sealed class SearchState {}

class SearchIdle extends SearchState {}

class SearchLoading extends SearchState {}

class SearchReady extends SearchState {
  SearchReady(this.cities);

  final List<City> cities;
}

class SearchFailed extends SearchState {
  SearchFailed(this.message);

  final String message;
}

class SearchBloc extends Bloc<SearchEvent, SearchState> {
  SearchBloc(this._api, this._store) : super(SearchIdle()) {
    on<SearchRequested>(_onSearch);
    on<SavedCitiesRequested>(_onSaved);
  }

  final WeatherApi _api;
  final CityStore _store;

  Future<void> _onSearch(SearchRequested event, Emitter<SearchState> emit) async {
    emit(SearchLoading());
    try {
      final cities = await _api.search(event.query);
      emit(SearchReady(cities));
    } on WeatherException catch (error) {
      emit(SearchFailed(error.message));
    }
  }

  Future<void> _onSaved(SavedCitiesRequested event, Emitter<SearchState> emit) async {
    final cities = await _store.saved();
    emit(SearchReady(cities));
  }
}
