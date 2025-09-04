import 'package:sqflite/sqflite.dart';
import '../database/database_helper.dart';
import '../models/task.dart';

class TaskRepository {
  final DatabaseHelper _databaseHelper = DatabaseHelper();

  Future<int> insert(Task task) async {
    final db = await _databaseHelper.database;
    return await db.insert('tasks', task.toMap());
  }

  Future<List<Task>> getAll() async {
    final db = await _databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'tasks',
      orderBy: 'date DESC',
    );
    
    return List.generate(maps.length, (i) {
      return Task.fromMap(maps[i]);
    });
  }

  Future<Task?> getById(int id) async {
    final db = await _databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'tasks',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return Task.fromMap(maps.first);
    }
    return null;
  }

  Future<int> update(Task task) async {
    final db = await _databaseHelper.database;
    return await db.update(
      'tasks',
      task.toMap(),
      where: 'id = ?',
      whereArgs: [task.id],
    );
  }

  Future<int> delete(int id) async {
    final db = await _databaseHelper.database;
    return await db.delete(
      'tasks',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Task>> getTasksByMainHobby(int mainHobbyId) async {
    final db = await _databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'tasks',
      where: 'main_hobby_id = ?',
      whereArgs: [mainHobbyId],
      orderBy: 'date DESC',
    );
    
    return List.generate(maps.length, (i) {
      return Task.fromMap(maps[i]);
    });
  }

  Future<List<Task>> getTasksBySubHobby(int subHobbyId) async {
    final db = await _databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'tasks',
      where: 'sub_hobby_id = ?',
      whereArgs: [subHobbyId],
      orderBy: 'date DESC',
    );
    
    return List.generate(maps.length, (i) {
      return Task.fromMap(maps[i]);
    });
  }

  Future<List<Task>> getTasksByDateRange(DateTime startDate, DateTime endDate) async {
    final db = await _databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'tasks',
      where: 'date >= ? AND date <= ?',
      whereArgs: [startDate.millisecondsSinceEpoch, endDate.millisecondsSinceEpoch],
      orderBy: 'date DESC',
    );
    
    return List.generate(maps.length, (i) {
      return Task.fromMap(maps[i]);
    });
  }

  Future<List<Task>> getWeeklyTasks(int mainHobbyId, DateTime startOfWeek) async {
    final endOfWeek = startOfWeek.add(const Duration(days: 6, hours: 23, minutes: 59, seconds: 59));
    
    final db = await _databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'tasks',
      where: 'main_hobby_id = ? AND date >= ? AND date <= ?',
      whereArgs: [mainHobbyId, startOfWeek.millisecondsSinceEpoch, endOfWeek.millisecondsSinceEpoch],
      orderBy: 'date DESC',
    );
    
    return List.generate(maps.length, (i) {
      return Task.fromMap(maps[i]);
    });
  }

  Future<int> getWeeklyTaskCount(int mainHobbyId, DateTime startOfWeek) async {
    final endOfWeek = startOfWeek.add(const Duration(days: 6, hours: 23, minutes: 59, seconds: 59));
    
    final db = await _databaseHelper.database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM tasks WHERE main_hobby_id = ? AND date >= ? AND date <= ?',
      [mainHobbyId, startOfWeek.millisecondsSinceEpoch, endOfWeek.millisecondsSinceEpoch],
    );
    
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> getTotalDurationForMainHobby(int mainHobbyId) async {
    final db = await _databaseHelper.database;
    final result = await db.rawQuery(
      'SELECT SUM(duration) as total FROM tasks WHERE main_hobby_id = ? AND is_completed = 1',
      [mainHobbyId],
    );
    
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> getWeeklyDurationForMainHobby(int mainHobbyId, DateTime startOfWeek) async {
    final endOfWeek = startOfWeek.add(const Duration(days: 6, hours: 23, minutes: 59, seconds: 59));
    
    final db = await _databaseHelper.database;
    final result = await db.rawQuery(
      'SELECT SUM(duration) as total FROM tasks WHERE main_hobby_id = ? AND date >= ? AND date <= ? AND is_completed = 1',
      [mainHobbyId, startOfWeek.millisecondsSinceEpoch, endOfWeek.millisecondsSinceEpoch],
    );
    
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> markAsCompleted(int taskId) async {
    final db = await _databaseHelper.database;
    return await db.update(
      'tasks',
      {'is_completed': 1},
      where: 'id = ?',
      whereArgs: [taskId],
    );
  }

  Future<int> markAsIncomplete(int taskId) async {
    final db = await _databaseHelper.database;
    return await db.update(
      'tasks',
      {'is_completed': 0},
      where: 'id = ?',
      whereArgs: [taskId],
    );
  }
}
