import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import '../providers/hobby_provider.dart';
import '../providers/task_provider.dart';
import '../widgets/section_header.dart';
import '../widgets/hobby_breakdown_widget.dart';

class WeeklyReport extends StatelessWidget {
  final DateTime startOfWeek;

  const WeeklyReport({super.key, required this.startOfWeek});

  @override
  Widget build(BuildContext context) {
    return Consumer2<HobbyProvider, TaskProvider>(
      builder: (context, hobbyProvider, taskProvider, child) {
        return Container(
          decoration: BoxDecoration(
            color: CupertinoColors.systemGrey6,
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHeader(
                icon: CupertinoIcons.chart_bar_alt_fill,
                title: 'Haftalık Rapor',
                iconColor: CupertinoColors.systemBlue,
              ),
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: hobbyProvider.hobbies.isEmpty
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(32),
                        child: Text(
                          'Rapor göstermek için hobi ekleyin',
                          style: TextStyle(
                            fontSize: 16,
                            color: CupertinoColors.systemGrey,
                          ),
                        ),
                      ),
                    )
                  : Column(
                      children: [
                        FutureBuilder<WeeklyReportData>(
                          future: _generateWeeklyReport(hobbyProvider, taskProvider),
                          builder: (context, snapshot) {
                            if (snapshot.connectionState == ConnectionState.waiting) {
                              return const Center(
                                child: CupertinoActivityIndicator(),
                              );
                            }

                            final data = snapshot.data!;
                            
                            return Column(
                              children: [
                                Row(
                              children: [
                                Expanded(
                                  child: Container(
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: CupertinoColors.white,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: CupertinoColors.systemGreen.withValues(alpha: 0.2),
                                        width: 1,
                                      ),
                                    ),
                                    child: Column(
                                      children: [
                                        Icon(
                                          CupertinoIcons.check_mark_circled_solid,
                                          color: CupertinoColors.systemGreen,
                                          size: 28,
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.only(top: 8),
                                          child: Text(
                                            data.totalTasksCompleted.toString(),
                                            style: TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.w700,
                                              color: CupertinoColors.systemGreen,
                                            ),
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.only(top: 4),
                                          child: Text(
                                            'Tamamlanan\nGörev',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: CupertinoColors.systemGrey,
                                              fontWeight: FontWeight.w500,
                                            ),
                                            textAlign: TextAlign.center,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.only(left: 12),
                                    child: Container(
                                      padding: const EdgeInsets.all(16),
                                      decoration: BoxDecoration(
                                        color: CupertinoColors.white,
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: CupertinoColors.systemBlue.withValues(alpha: 0.2),
                                          width: 1,
                                        ),
                                      ),
                                      child: Column(
                                        children: [
                                          Icon(
                                            CupertinoIcons.clock_solid,
                                            color: CupertinoColors.systemBlue,
                                            size: 28,
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.only(top: 8),
                                            child: Text(
                                              '${(data.totalMinutesSpent / 60).toStringAsFixed(1)}h',
                                              style: TextStyle(
                                                fontSize: 18,
                                                fontWeight: FontWeight.w700,
                                                color: CupertinoColors.systemBlue,
                                              ),
                                            ),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.only(top: 4),
                                            child: Text(
                                              'Toplam\nSüre',
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color: CupertinoColors.systemGrey,
                                                fontWeight: FontWeight.w500,
                                              ),
                                              textAlign: TextAlign.center,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.only(left: 12),
                                    child: Container(
                                      padding: const EdgeInsets.all(16),
                                      decoration: BoxDecoration(
                                        color: CupertinoColors.white,
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: CupertinoColors.systemOrange.withValues(alpha: 0.2),
                                          width: 1,
                                        ),
                                      ),
                                      child: Column(
                                        children: [
                                          Icon(
                                            CupertinoIcons.scope,
                                            color: CupertinoColors.systemOrange,
                                            size: 28,
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.only(top: 8),
                                            child: Text(
                                              data.completedTargets.toString(),
                                              style: TextStyle(
                                                fontSize: 18,
                                                fontWeight: FontWeight.w700,
                                                color: CupertinoColors.systemOrange,
                                              ),
                                            ),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.only(top: 4),
                                            child: Text(
                                              'Hedef\nTamamlandı',
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color: CupertinoColors.systemGrey,
                                                fontWeight: FontWeight.w500,
                                              ),
                                              textAlign: TextAlign.center,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                                Padding(
                                  padding: const EdgeInsets.only(top: 16),
                                  child: HobbyBreakdownWidget(data: data),
                                ),
                              ],
                            );
                          },
                        ),
                      ],
                    ),
              ),
            ],
          ),
        );
      },
    );
  }


  Future<WeeklyReportData> _generateWeeklyReport(
    HobbyProvider hobbyProvider,
    TaskProvider taskProvider,
  ) async {
    int totalTasksCompleted = 0;
    int totalMinutesSpent = 0;
    int completedTargets = 0;
    List<HobbyStat> hobbyStats = [];

    for (final hobby in hobbyProvider.hobbies) {
      final weeklyCount = await taskProvider.getWeeklyTaskCount(hobby.id!, startOfWeek);
      final weeklyDuration = await taskProvider.getWeeklyDurationForMainHobby(hobby.id!, startOfWeek);
      
      totalTasksCompleted += weeklyCount;
      totalMinutesSpent += weeklyDuration;
      
      if (weeklyCount >= hobby.targetRepeat) {
        completedTargets++;
      }
      
      hobbyStats.add(HobbyStat(
        hobbyName: hobby.name,
        completedCount: weeklyCount,
        targetRepeat: hobby.targetRepeat,
        totalMinutes: weeklyDuration,
      ));
    }

    // En çok çalışılan hobiye göre sırala
    hobbyStats.sort((a, b) => b.totalMinutes.compareTo(a.totalMinutes));

    return WeeklyReportData(
      totalTasksCompleted: totalTasksCompleted,
      totalMinutesSpent: totalMinutesSpent,
      completedTargets: completedTargets,
      hobbyStats: hobbyStats,
    );
  }
}

class WeeklyReportData {
  final int totalTasksCompleted;
  final int totalMinutesSpent;
  final int completedTargets;
  final List<HobbyStat> hobbyStats;

  WeeklyReportData({
    required this.totalTasksCompleted,
    required this.totalMinutesSpent,
    required this.completedTargets,
    required this.hobbyStats,
  });
}

class HobbyStat {
  final String hobbyName;
  final int completedCount;
  final int targetRepeat;
  final int totalMinutes;

  HobbyStat({
    required this.hobbyName,
    required this.completedCount,
    required this.targetRepeat,
    required this.totalMinutes,
  });
}
