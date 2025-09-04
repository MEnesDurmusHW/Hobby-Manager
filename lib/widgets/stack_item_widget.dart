import 'package:flutter/cupertino.dart';

class StackItemWidget extends StatelessWidget {
  final dynamic hobbyWithScore;
  final int rank;
  final VoidCallback? onTap;

  const StackItemWidget({
    super.key,
    required this.hobbyWithScore,
    required this.rank,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isTargetMet = hobbyWithScore.currentWeeklyCount >= hobbyWithScore.hobby.targetRepeat;
    
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: isTargetMet 
                    ? CupertinoColors.systemGreen
                    : _getRankColor(rank),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: isTargetMet
                    ? const Icon(
                        CupertinoIcons.check_mark,
                        color: CupertinoColors.white,
                        size: 12,
                      )
                    : Text(
                        rank.toString(),
                        style: const TextStyle(
                          color: CupertinoColors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hobbyWithScore.hobby.name,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: isTargetMet 
                        ? CupertinoColors.systemGreen
                        : CupertinoColors.label,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Row(
                    children: [
                      Text(
                        '${hobbyWithScore.currentWeeklyCount}/${hobbyWithScore.hobby.targetRepeat}',
                        style: const TextStyle(
                          fontSize: 13,
                          color: CupertinoColors.systemGrey,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: _getImportanceColor(hobbyWithScore.hobby.importance).withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'Önem: ${hobbyWithScore.hobby.importance}',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: _getImportanceColor(hobbyWithScore.hobby.importance),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                hobbyWithScore.stackScore.toStringAsFixed(1),
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: isTargetMet 
                      ? CupertinoColors.systemGreen
                      : CupertinoColors.systemBlue,
                ),
              ),
              const Text(
                'puan',
                style: TextStyle(
                  fontSize: 12,
                  color: CupertinoColors.systemGrey2,
                ),
              ),
            ],
          ),
        ],
        ),
      ),
    );
  }

  Color _getRankColor(int rank) {
    switch (rank) {
      case 1:
        return CupertinoColors.systemOrange;
      case 2:
        return CupertinoColors.systemBlue;
      case 3:
        return CupertinoColors.systemPurple;
      default:
        return CupertinoColors.systemGrey;
    }
  }

  Color _getImportanceColor(double importance) {
    final importanceLevel = importance.round();
    switch (importanceLevel) {
      case 1:
        return CupertinoColors.systemGrey;
      case 2:
        return CupertinoColors.systemBlue;
      case 3:
        return CupertinoColors.systemOrange;
      case 4:
        return CupertinoColors.systemRed;
      case 5:
        return CupertinoColors.systemPurple;
      default:
        return CupertinoColors.systemGrey;
    }
  }
}
