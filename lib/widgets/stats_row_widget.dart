import 'package:flutter/cupertino.dart';
import '../providers/hobby_provider.dart';
import '../providers/task_provider.dart';
import '../widgets/stat_card.dart';
import '../utils/summary_data_calculator.dart';

class StatsRowWidget extends StatelessWidget {
  final HobbyProvider hobbyProvider;
  final TaskProvider taskProvider;
  final DateTime startOfWeek;

  const StatsRowWidget({
    super.key,
    required this.hobbyProvider,
    required this.taskProvider,
    required this.startOfWeek,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: StatCard(
            icon: CupertinoIcons.list_bullet,
            value: hobbyProvider.hobbies.length.toString(),
            label: 'Toplam\nHobi',
            color: CupertinoColors.systemBlue,
          ),
        ),
        Expanded(
          child: FutureBuilder<int>(
            future: SummaryDataCalculator.calculateWeeklyTaskCount(
              hobbyProvider,
              taskProvider,
              startOfWeek,
            ),
            builder: (context, snapshot) {
              return StatCard(
                icon: CupertinoIcons.check_mark_circled,
                value: snapshot.data?.toString() ?? '0',
                label: 'Bu Hafta\nGörev',
                color: CupertinoColors.systemGreen,
                margin: const EdgeInsets.only(left: 12),
              );
            },
          ),
        ),
        Expanded(
          child: FutureBuilder<int>(
            future: SummaryDataCalculator.calculateCompletedTargets(
              hobbyProvider,
              taskProvider,
              startOfWeek,
            ),
            builder: (context, snapshot) {
              return StatCard(
                icon: CupertinoIcons.scope,
                value: snapshot.data?.toString() ?? '0',
                label: 'Hedef\nTamamlandı',
                color: CupertinoColors.systemOrange,
                margin: const EdgeInsets.only(left: 12),
              );
            },
          ),
        ),
      ],
    );
  }
}
