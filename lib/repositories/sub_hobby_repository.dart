import 'package:sqflite/sqflite.dart';
import '../database/database_helper.dart';
import '../models/sub_hobby.dart';

class SubHobbyRepository {
  final DatabaseHelper _databaseHelper = DatabaseHelper();

  Future<List<SubHobby>> getAllSubHobbies() async {
    final db = await _databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'sub_hobbies',
      orderBy: 'name ASC',
    );

    return List.generate(maps.length, (i) {
      return SubHobby.fromMap(maps[i]);
    });
  }

  Future<List<SubHobby>> getSubHobbiesByMainHobbyId(int mainHobbyId) async {
    final db = await _databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'sub_hobbies',
      where: 'main_hobby_id = ?',
      whereArgs: [mainHobbyId],
      orderBy: 'name ASC',
    );

    return List.generate(maps.length, (i) {
      return SubHobby.fromMap(maps[i]);
    });
  }

  Future<SubHobby?> getSubHobbyById(int id) async {
    final db = await _databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'sub_hobbies',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return SubHobby.fromMap(maps.first);
    }
    return null;
  }

  Future<int> insertSubHobby(SubHobby subHobby) async {
    final db = await _databaseHelper.database;
    
    // Maximum 5 alt hobi kontrolü (ana hobi başına)
    final count = await getSubHobbyCountByMainHobbyId(subHobby.mainHobbyId);
    if (count >= 5) {
      throw Exception('Her ana hobi için maksimum 5 alt hobi oluşturabilirsiniz');
    }
    
    return await db.insert(
      'sub_hobbies',
      subHobby.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> updateSubHobby(SubHobby subHobby) async {
    final db = await _databaseHelper.database;
    await db.update(
      'sub_hobbies',
      subHobby.toMap(),
      where: 'id = ?',
      whereArgs: [subHobby.id],
    );
  }

  Future<void> deleteSubHobby(int id) async {
    final db = await _databaseHelper.database;
    await db.delete(
      'sub_hobbies',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteSubHobbiesByMainHobbyId(int mainHobbyId) async {
    final db = await _databaseHelper.database;
    await db.delete(
      'sub_hobbies',
      where: 'main_hobby_id = ?',
      whereArgs: [mainHobbyId],
    );
  }

  Future<int> getSubHobbyCountByMainHobbyId(int mainHobbyId) async {
    final db = await _databaseHelper.database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM sub_hobbies WHERE main_hobby_id = ?',
      [mainHobbyId],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<bool> canAddSubHobby(int mainHobbyId) async {
    final count = await getSubHobbyCountByMainHobbyId(mainHobbyId);
    return count < 5;
  }

  Future<List<SubHobby>> searchSubHobbies(String query, {int? mainHobbyId}) async {
    final db = await _databaseHelper.database;
    
    String whereClause = 'name LIKE ?';
    List<dynamic> whereArgs = ['%$query%'];
    
    if (mainHobbyId != null) {
      whereClause += ' AND main_hobby_id = ?';
      whereArgs.add(mainHobbyId);
    }
    
    final List<Map<String, dynamic>> maps = await db.query(
      'sub_hobbies',
      where: whereClause,
      whereArgs: whereArgs,
      orderBy: 'name ASC',
    );

    return List.generate(maps.length, (i) {
      return SubHobby.fromMap(maps[i]);
    });
  }

  Future<int> getTotalSubHobbyCount() async {
    final db = await _databaseHelper.database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM sub_hobbies');
    return Sqflite.firstIntValue(result) ?? 0;
  }
}
