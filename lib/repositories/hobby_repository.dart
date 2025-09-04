import '../database/database_helper.dart';
import '../models/main_hobby.dart';

class HobbyRepository {
  final DatabaseHelper _databaseHelper = DatabaseHelper();

  Future<int> insert(MainHobby hobby) async {
    final db = await _databaseHelper.database;
    return await db.insert('main_hobbies', hobby.toMap());
  }

  Future<List<MainHobby>> getAll() async {
    final db = await _databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query('main_hobbies');
    
    return List.generate(maps.length, (i) {
      return MainHobby.fromMap(maps[i]);
    });
  }

  Future<MainHobby?> getById(int id) async {
    final db = await _databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'main_hobbies',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return MainHobby.fromMap(maps.first);
    }
    return null;
  }

  Future<int> update(MainHobby hobby) async {
    final db = await _databaseHelper.database;
    return await db.update(
      'main_hobbies',
      hobby.toMap(),
      where: 'id = ?',
      whereArgs: [hobby.id],
    );
  }

  Future<int> delete(int id) async {
    final db = await _databaseHelper.database;
    return await db.delete(
      'main_hobbies',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<MainHobby>> getByLocation(String location) async {
    final db = await _databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'main_hobbies',
      where: 'location = ?',
      whereArgs: [location],
    );
    
    return List.generate(maps.length, (i) {
      return MainHobby.fromMap(maps[i]);
    });
  }

  Future<List<MainHobby>> getByEnergyLevel(int energy) async {
    final db = await _databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'main_hobbies',
      where: 'energy = ?',
      whereArgs: [energy],
    );
    
    return List.generate(maps.length, (i) {
      return MainHobby.fromMap(maps[i]);
    });
  }

  Future<int> getMainHobbyCount() async {
    final db = await _databaseHelper.database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM main_hobbies');
    return result.first['count'] as int? ?? 0;
  }

  Future<bool> canAddMainHobby() async {
    final count = await getMainHobbyCount();
    return count < 5;
  }
}
