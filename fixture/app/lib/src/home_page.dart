import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:upgrade_fixture/src/city_store.dart';
import 'package:upgrade_fixture/src/forecast_provider.dart';
import 'package:upgrade_fixture/src/injector.dart';
import 'package:upgrade_fixture/src/models.dart';
import 'package:upgrade_fixture/src/search_bloc.dart';
import 'package:upgrade_fixture/src/weather_api.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SearchBloc(getIt<WeatherApi>(), getIt<CityStore>()),
      child: const _HomeView(),
    );
  }
}

class _HomeView extends ConsumerStatefulWidget {
  const _HomeView();

  @override
  ConsumerState<_HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends ConsumerState<_HomeView> {
  final _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final city = ref.watch(selectedCityProvider);
    final forecast = ref.watch(forecastProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Weather')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              key: const Key('city-query'),
              controller: _query,
              decoration: const InputDecoration(labelText: 'City'),
            ),
            const SizedBox(height: 8),
            FilledButton(
              key: const Key('search'),
              onPressed: () {
                context.read<SearchBloc>().add(SearchRequested(_query.text));
              },
              child: const Text('Search'),
            ),
            const SizedBox(height: 12),
            if (city == null)
              const Text('Pick a city')
            else
              forecast.when(
                data: (value) {
                  if (value == null) {
                    return const Text('Pick a city');
                  }
                  return Text(
                    '${value.cityName}: ${value.temperatureC.toStringAsFixed(1)} C',
                    key: const Key('forecast'),
                  );
                },
                error: (error, _) => Text('$error', key: const Key('forecast-error')),
                loading: () => const Text('Loading forecast', key: Key('forecast-loading')),
              ),
            const SizedBox(height: 12),
            Expanded(
              child: BlocBuilder<SearchBloc, SearchState>(
                builder: (context, state) {
                  if (state is SearchLoading) {
                    return const Text('Searching', key: Key('search-loading'));
                  }
                  if (state is SearchFailed) {
                    return Text(state.message, key: const Key('search-error'));
                  }
                  final cities = state is SearchReady ? state.cities : const <City>[];
                  return ListView(
                    children: [
                      for (final city in cities)
                        ListTile(
                          key: Key('city-${city.id}'),
                          title: Text(city.label),
                          onTap: () {
                            ref.read(selectedCityProvider.notifier).choose(city);
                          },
                        ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
