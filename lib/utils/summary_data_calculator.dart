import '../providers/hobby_provider.dart';
import '../providers/task_provider.dart';

class SummaryDataCalculator {
  static Future<int> calculateWeeklyTaskCount(
    HobbyProvider hobbyProvider,
    TaskProvider taskProvider,
    DateTime startOfWeek,
  ) async {
    int totalTasks = 0;
    for (final hobby in hobbyProvider.hobbies) {
      final count = await taskProvider.getWeeklyTaskCount(hobby.id!, startOfWeek);
      totalTasks += count;
    }
    return totalTasks;
  }

  static Future<int> calculateCompletedTargets(
    HobbyProvider hobbyProvider,
    TaskProvider taskProvider,
    DateTime startOfWeek,
  ) async {
    int completedTargets = 0;
    for (final hobby in hobbyProvider.hobbies) {
      final count = await taskProvider.getWeeklyTaskCount(hobby.id!, startOfWeek);
      if (count >= hobby.targetRepeat) {
        completedTargets++;
      }
    }
    return completedTargets;
  }
}
