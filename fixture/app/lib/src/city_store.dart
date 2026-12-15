import 'package:sembast/sembast_memory.dart';
import 'package:upgrade_fixture/src/models.dart';

class CityStore {
  CityStore(this._database);

  final Database _database;
  final _cities = stringMapStoreFactory.store('saved_cities');

  static Future<CityStore> openMemory() async {
    final database = await databaseFactoryMemory.openDatabase('saved_cities');
    return CityStore(database);
  }

  Future<void> save(City city) {
    return _cities.record(city.id).put(_database, city.toMap());
  }

  Future<List<City>> saved() async {
    final rows = await _cities.find(_database);
    return [for (final row in rows) City.fromMap(row.key, row.value)];
  }
}
