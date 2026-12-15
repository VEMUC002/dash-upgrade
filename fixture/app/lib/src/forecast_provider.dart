import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:upgrade_fixture/src/city_store.dart';
import 'package:upgrade_fixture/src/injector.dart';
import 'package:upgrade_fixture/src/models.dart';
import 'package:upgrade_fixture/src/weather_api.dart';

final selectedCityProvider = NotifierProvider<SelectedCity, City?>(SelectedCity.new);

class SelectedCity extends Notifier<City?> {
  @override
  City? build() => null;

  void choose(City city) {
    state = city;
  }
}

final forecastProvider = FutureProvider<Forecast?>((ref) async {
  final city = ref.watch(selectedCityProvider);
  if (city == null) {
    return null;
  }

  await getIt<CityStore>().save(city);
  return getIt<WeatherApi>().forecast(city);
});
