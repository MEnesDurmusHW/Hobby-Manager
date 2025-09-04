import 'package:flutter/foundation.dart';
import '../models/task.dart';
import '../repositories/task_repository.dart';

class TaskProvider extends ChangeNotifier {
  final TaskRepository _taskRepository = TaskRepository();
  
  List<Task> _tasks = [];
  bool _isLoading = false;

  List<Task> get tasks => _tasks;
  bool get isLoading => _isLoading;

  Future<void> loadTasks() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      _tasks = await _taskRepository.getAll();
    } catch (e) {
      debugPrint('Error loading tasks: $e');
    }
    
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addTask(Task task) async {
    try {
      final id = await _taskRepository.insert(task);
      final newTask = task.copyWith(id: id);
      _tasks.add(newTask);
      _tasks.sort((a, b) => b.date.compareTo(a.date));
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding task: $e');
      rethrow;
    }
  }

  Future<void> updateTask(Task task) async {
    try {
      await _taskRepository.update(task);
      final index = _tasks.indexWhere((t) => t.id == task.id);
      if (index != -1) {
        _tasks[index] = task;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error updating task: $e');
      rethrow;
    }
  }

  Future<void> deleteTask(int id) async {
    try {
      await _taskRepository.delete(id);
      _tasks.removeWhere((task) => task.id == id);
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting task: $e');
      rethrow;
    }
  }

  Future<void> markTaskAsCompleted(int taskId) async {
    try {
      await _taskRepository.markAsCompleted(taskId);
      final index = _tasks.indexWhere((t) => t.id == taskId);
      if (index != -1) {
        _tasks[index] = _tasks[index].copyWith(isCompleted: true);
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error marking task as completed: $e');
      rethrow;
    }
  }

  Future<void> markTaskAsIncomplete(int taskId) async {
    try {
      await _taskRepository.markAsIncomplete(taskId);
      final index = _tasks.indexWhere((t) => t.id == taskId);
      if (index != -1) {
        _tasks[index] = _tasks[index].copyWith(isCompleted: false);
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error marking task as incomplete: $e');
      rethrow;
    }
  }

  Future<List<Task>> getTasksByMainHobby(int mainHobbyId) async {
    return await _taskRepository.getTasksByMainHobby(mainHobbyId);
  }

  Future<List<Task>> getTasksBySubHobby(int subHobbyId) async {
    return await _taskRepository.getTasksBySubHobby(subHobbyId);
  }

  Future<List<Task>> getWeeklyTasks(int mainHobbyId, DateTime startOfWeek) async {
    return await _taskRepository.getWeeklyTasks(mainHobbyId, startOfWeek);
  }

  Future<int> getWeeklyTaskCount(int mainHobbyId, DateTime startOfWeek) async {
    return await _taskRepository.getWeeklyTaskCount(mainHobbyId, startOfWeek);
  }

  Future<int> getTotalDurationForMainHobby(int mainHobbyId) async {
    return await _taskRepository.getTotalDurationForMainHobby(mainHobbyId);
  }

  Future<int> getWeeklyDurationForMainHobby(int mainHobbyId, DateTime startOfWeek) async {
    return await _taskRepository.getWeeklyDurationForMainHobby(mainHobbyId, startOfWeek);
  }

  Task? getTaskById(int id) {
    try {
      return _tasks.firstWhere((task) => task.id == id);
    } catch (e) {
      return null;
    }
  }
}
