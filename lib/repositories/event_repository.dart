import '../database/database_helper.dart';
import '../models/event.dart';

class EventRepository {
  final DatabaseHelper _databaseHelper = DatabaseHelper();

  Future<int> insert(Event event) async {
    final db = await _databaseHelper.database;
    return await db.insert('events', event.toMap());
  }

  Future<List<Event>> getAll() async {
    final db = await _databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'events',
      orderBy: 'date_time ASC',
    );
    
    return List.generate(maps.length, (i) {
      return Event.fromMap(maps[i]);
    });
  }

  Future<Event?> getById(int id) async {
    final db = await _databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'events',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return Event.fromMap(maps.first);
    }
    return null;
  }

  Future<int> update(Event event) async {
    final db = await _databaseHelper.database;
    return await db.update(
      'events',
      event.toMap(),
      where: 'id = ?',
      whereArgs: [event.id],
    );
  }

  Future<int> delete(int id) async {
    final db = await _databaseHelper.database;
    return await db.delete(
      'events',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Event>> getEventsByDateRange(DateTime startDate, DateTime endDate) async {
    final db = await _databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'events',
      where: 'date_time >= ? AND date_time <= ?',
      whereArgs: [startDate.millisecondsSinceEpoch, endDate.millisecondsSinceEpoch],
      orderBy: 'date_time ASC',
    );
    
    return List.generate(maps.length, (i) {
      return Event.fromMap(maps[i]);
    });
  }

  Future<List<Event>> getEventsForDay(DateTime date) async {
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = DateTime(date.year, date.month, date.day, 23, 59, 59);
    
    return await getEventsByDateRange(startOfDay, endOfDay);
  }

  Future<List<Event>> getEventsForWeek(DateTime startOfWeek) async {
    final endOfWeek = startOfWeek.add(const Duration(days: 6));
    return await getEventsByDateRange(startOfWeek, endOfWeek);
  }

  Future<List<Event>> getUpcomingEvents(int limit) async {
    final db = await _databaseHelper.database;
    final now = DateTime.now().millisecondsSinceEpoch;
    
    final List<Map<String, dynamic>> maps = await db.query(
      'events',
      where: 'date_time >= ?',
      whereArgs: [now],
      orderBy: 'date_time ASC',
      limit: limit,
    );
    
    return List.generate(maps.length, (i) {
      return Event.fromMap(maps[i]);
    });
  }

  /// Belirli bir hobi için tarih aralığındaki eventleri getir
  Future<List<Event>> getEventsForHobby(int hobbyId, DateTime startDate, DateTime endDate) async {
    final db = await _databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'events',
      where: 'main_hobby_id = ? AND date_time >= ? AND date_time <= ?',
      whereArgs: [hobbyId, startDate.millisecondsSinceEpoch, endDate.millisecondsSinceEpoch],
      orderBy: 'date_time ASC',
    );
    
    return List.generate(maps.length, (i) {
      return Event.fromMap(maps[i]);
    });
  }
}
