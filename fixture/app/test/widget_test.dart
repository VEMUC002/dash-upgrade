import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:upgrade_fixture/src/city_store.dart';
import 'package:upgrade_fixture/src/forecast_provider.dart';
import 'package:upgrade_fixture/src/home_page.dart';
import 'package:upgrade_fixture/src/injector.dart';
import 'package:upgrade_fixture/src/models.dart';
import 'package:upgrade_fixture/src/weather_api.dart';

void main() {
  const london = City(
    id: '51.5,-0.12',
    name: 'London',
    country: 'United Kingdom',
    latitude: 51.5,
    longitude: -0.12,
  );

  setUp(() async {
    await configureDependencies(
      api: const _FakeWeatherApi(london),
      store: await CityStore.openMemory(),
    );
  });

  tearDown(() => getIt.reset());

  test('forecast provider saves the city and returns the temperature', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.read(selectedCityProvider.notifier).choose(london);

    final forecast = await container.read(forecastProvider.future);

    expect(forecast!.temperatureC, 12);
    final saved = await getIt<CityStore>().saved();
    expect(saved.single.name, 'London');
  });

  testWidgets('home shows the search form before a city is chosen', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MaterialApp(home: HomePage())));

    expect(find.text('Pick a city'), findsOneWidget);
    expect(find.text('Search'), findsOneWidget);
    expect(find.byKey(const Key('city-query')), findsOneWidget);
  });
}

class _FakeWeatherApi implements WeatherApi {
  const _FakeWeatherApi(this.city);

  final City city;

  @override
  Future<List<City>> search(String query) async => [city];

  @override
  Future<Forecast> forecast(City city) async {
    return Forecast(cityName: city.name, temperatureC: 12);
  }
}
