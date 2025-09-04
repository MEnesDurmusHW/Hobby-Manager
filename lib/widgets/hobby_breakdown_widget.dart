import 'package:flutter/cupertino.dart';
import '../subviews/weekly_report.dart';

class HobbyBreakdownWidget extends StatelessWidget {
  final WeeklyReportData data;

  const HobbyBreakdownWidget({
    super.key,
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: CupertinoColors.secondarySystemGroupedBackground.resolveFrom(context),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: CupertinoColors.systemGrey4,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Hobi Detayları',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: data.hobbyStats.length,
            separatorBuilder: (context, index) => Container(
              height: 1,
              color: CupertinoColors.systemGrey5,
            ),
            itemBuilder: (context, index) {
              final stat = data.hobbyStats[index];
              return HobbyStatItemWidget(stat: stat);
            },
          ),
        ],
      ),
    );
  }
}

class HobbyStatItemWidget extends StatelessWidget {
  final HobbyStat stat;

  const HobbyStatItemWidget({
    super.key,
    required this.stat,
  });

  @override
  Widget build(BuildContext context) {
    final progress = stat.targetRepeat > 0 
        ? (stat.completedCount / stat.targetRepeat).clamp(0.0, 1.0)
        : 0.0;
    
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  stat.hobbyName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    '${stat.completedCount}/${stat.targetRepeat} görev • ${stat.totalMinutes} dk',
                    style: const TextStyle(
                      fontSize: 14,
                      color: CupertinoColors.systemGrey,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Container(
                    height: 6,
                    decoration: BoxDecoration(
                      color: CupertinoColors.systemGrey5,
                      borderRadius: BorderRadius.circular(3),
                    ),
                    child: FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: progress,
                      child: Container(
                        decoration: BoxDecoration(
                          color: _getProgressColor(progress),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: _getProgressColor(progress).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${(progress * 100).toStringAsFixed(0)}%',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: _getProgressColor(progress),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getProgressColor(double progress) {
    if (progress >= 1.0) return CupertinoColors.systemGreen;
    if (progress >= 0.7) return CupertinoColors.systemOrange;
    return CupertinoColors.systemRed;
  }
}
