import 'package:sqflite/sqflite.dart';
import '../database/database_helper.dart';
import '../models/main_hobby.dart';

class MainHobbyRepository {
  final DatabaseHelper _databaseHelper = DatabaseHelper();

  Future<List<MainHobby>> getAllMainHobbies() async {
    final db = await _databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'main_hobbies',
      orderBy: 'name ASC',
    );

    return List.generate(maps.length, (i) {
      return MainHobby.fromMap(maps[i]);
    });
  }

  Future<MainHobby?> getMainHobbyById(int id) async {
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

  Future<int> insertMainHobby(MainHobby mainHobby) async {
    final db = await _databaseHelper.database;
    
    // Maximum 5 ana hobi kontrolü
    final count = await getMainHobbyCount();
    if (count >= 5) {
      throw Exception('Maksimum 5 ana hobi oluşturabilirsiniz');
    }
    
    return await db.insert(
      'main_hobbies',
      mainHobby.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> updateMainHobby(MainHobby mainHobby) async {
    final db = await _databaseHelper.database;
    await db.update(
      'main_hobbies',
      mainHobby.toMap(),
      where: 'id = ?',
      whereArgs: [mainHobby.id],
    );
  }

  Future<void> deleteMainHobby(int id) async {
    final db = await _databaseHelper.database;
    await db.delete(
      'main_hobbies',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> getMainHobbyCount() async {
    final db = await _databaseHelper.database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM main_hobbies');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<bool> canAddMainHobby() async {
    final count = await getMainHobbyCount();
    return count < 5;
  }

  Future<List<MainHobby>> searchMainHobbies(String query) async {
    final db = await _databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'main_hobbies',
      where: 'name LIKE ?',
      whereArgs: ['%$query%'],
      orderBy: 'name ASC',
    );

    return List.generate(maps.length, (i) {
      return MainHobby.fromMap(maps[i]);
    });
  }
}
