import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:upgrade_fixture/src/city_store.dart';
import 'package:upgrade_fixture/src/weather_api.dart';

final GetIt getIt = GetIt.instance;

Future<void> configureDependencies({WeatherApi? api, CityStore? store}) async {
  await getIt.reset();
  getIt.registerSingleton<CityStore>(store ?? await CityStore.openMemory());
  getIt.registerSingleton<WeatherApi>(api ?? OpenMeteoWeatherApi(http.Client()));
}
