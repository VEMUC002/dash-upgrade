import 'package:flutter_test/flutter_test.dart';
import 'package:upgrade_fixture/src/city_store.dart';
import 'package:upgrade_fixture/src/models.dart';

void main() {
  test('saves and reads a city', () async {
    final store = await CityStore.openMemory();
    const city = City(
      id: '1',
      name: 'Paris',
      country: 'France',
      latitude: 48.8,
      longitude: 2.3,
    );

    await store.save(city);
    final saved = await store.saved();

    expect(saved.single.name, 'Paris');
  });
}
