import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:upgrade_fixture/src/models.dart';

abstract class WeatherApi {
  Future<List<City>> search(String query);

  Future<Forecast> forecast(City city);
}

class OpenMeteoWeatherApi implements WeatherApi {
  OpenMeteoWeatherApi(this._client);

  final http.Client _client;

  static final _geocode = Uri.parse('https://geocoding-api.open-meteo.com/v1/search');
  static final _forecast = Uri.parse('https://api.open-meteo.com/v1/forecast');

  @override
  Future<List<City>> search(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      return const [];
    }

    final response = await _client.get(
      _geocode.replace(queryParameters: {'name': trimmed, 'count': '5'}),
    );
    if (response.statusCode != 200) {
      throw WeatherException('City search failed (${response.statusCode})');
    }

    final body = json.decode(response.body);
    if (body is! Map<String, dynamic>) {
      return const [];
    }
    final results = body['results'];
    if (results is! List) {
      return const [];
    }

    return [
      for (final row in results)
        if (row is Map<String, dynamic>)
          City(
            id: '${row['latitude']},${row['longitude']}',
            name: row['name'] as String? ?? '',
            country: row['country'] as String? ?? '',
            latitude: (row['latitude'] as num?)?.toDouble() ?? 0,
            longitude: (row['longitude'] as num?)?.toDouble() ?? 0,
          ),
    ];
  }

  @override
  Future<Forecast> forecast(City city) async {
    final response = await _client.get(
      _forecast.replace(
        queryParameters: {
          'latitude': '${city.latitude}',
          'longitude': '${city.longitude}',
          'current': 'temperature_2m',
        },
      ),
    );
    if (response.statusCode != 200) {
      throw WeatherException('Forecast failed (${response.statusCode})');
    }

    final body = json.decode(response.body);
    if (body is! Map<String, dynamic>) {
      throw WeatherException('Forecast response was empty');
    }
    final current = body['current'];
    final temperature = current is Map<String, dynamic> ? current['temperature_2m'] : null;
    if (temperature is! num) {
      throw WeatherException('Forecast response had no temperature');
    }

    return Forecast(cityName: city.name, temperatureC: temperature.toDouble());
  }
}

class WeatherException implements Exception {
  WeatherException(this.message);

  final String message;

  @override
  String toString() => message;
}
