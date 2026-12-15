class City {
  const City({
    required this.id,
    required this.name,
    required this.country,
    required this.latitude,
    required this.longitude,
  });

  final String id;
  final String name;
  final String country;
  final double latitude;
  final double longitude;

  String get label => '$name, $country';

  Map<String, Object?> toMap() {
    return {
      'name': name,
      'country': country,
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  static City fromMap(String id, Map<String, Object?> map) {
    return City(
      id: id,
      name: map['name'] as String? ?? '',
      country: map['country'] as String? ?? '',
      latitude: (map['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (map['longitude'] as num?)?.toDouble() ?? 0,
    );
  }
}

class Forecast {
  const Forecast({required this.cityName, required this.temperatureC});

  final String cityName;
  final double temperatureC;
}
