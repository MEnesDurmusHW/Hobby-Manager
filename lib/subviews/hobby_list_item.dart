import 'package:flutter/cupertino.dart';
import '../models/main_hobby.dart';

class HobbyListItem extends StatelessWidget {
  final MainHobby hobby;
  final VoidCallback onTap;

  const HobbyListItem({
    super.key,
    required this.hobby,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: CupertinoColors.secondarySystemGroupedBackground.resolveFrom(context),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: CupertinoColors.systemGrey4,
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: _getImportanceColor(hobby.importance),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: _getImportanceColor(hobby.importance).withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _formatImportanceScore(hobby.importance),
                      style: const TextStyle(
                        color: CupertinoColors.secondarySystemGroupedBackground.resolveFrom(context),
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                      decoration: BoxDecoration(
                        color: CupertinoColors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        _getImportanceLevelText(hobby.importance),
                        style: const TextStyle(
                          color: CupertinoColors.secondarySystemGroupedBackground.resolveFrom(context),
                          fontSize: 8,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    hobby.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Duration
                        Row(
                          children: [
                            Icon(
                              CupertinoIcons.clock,
                              size: 14,
                              color: CupertinoColors.systemGrey,
                            ),
                            Padding(
                              padding: const EdgeInsets.only(left: 4),
                              child: Text(
                                '${hobby.duration} dk',
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: CupertinoColors.systemGrey,
                                ),
                              ),
                            ),
                          ],
                        ),
                        // Target Repeat
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Row(
                            children: [
                              Icon(
                                CupertinoIcons.repeat,
                                size: 14,
                                color: CupertinoColors.systemGrey,
                              ),
                              Padding(
                                padding: const EdgeInsets.only(left: 4),
                                child: Text(
                                  _getFrequencyText(hobby.targetRepeat),
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: CupertinoColors.systemGrey,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Location (if exists)
                        if (hobby.location != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Row(
                              children: [
                                Icon(
                                  CupertinoIcons.location,
                                  size: 14,
                                  color: CupertinoColors.systemGrey,
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(left: 4),
                                  child: Expanded(
                                    child: Text(
                                      hobby.location!,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: CupertinoColors.systemGrey,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getEnergyColor(hobby.energy).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _getEnergyIcon(hobby.energy),
                        size: 12,
                        color: _getEnergyColor(hobby.energy),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(left: 2),
                        child: Text(
                          _getEnergyText(hobby.energy),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: _getEnergyColor(hobby.energy),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: Icon(
                    CupertinoIcons.chevron_right,
                    size: 16,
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

  Color _getImportanceColor(double importance) {
    if (importance >= 5) {
      return CupertinoColors.systemPurple;
    } else if (importance >= 4) {
      return CupertinoColors.systemRed;
    } else if (importance >= 3) {
      return CupertinoColors.systemOrange;
    } else if (importance >= 2) {
      return CupertinoColors.systemBlue;
    } else {
      return CupertinoColors.systemGrey;
    }
  }

  String _formatImportanceScore(double importance) {
    if (importance == importance.roundToDouble()) {
      return importance.toInt().toString();
    } else {
      return importance.toStringAsFixed(1);
    }
  }

  String _getImportanceLevelText(double importance) {
    if (importance >= 4.5) {
      return 'KRİTİK';
    } else if (importance >= 3.5) {
      return 'YÜKSEK';
    } else if (importance >= 2.5) {
      return 'ORTA';
    } else if (importance >= 1.5) {
      return 'DÜŞÜK';
    } else {
      return 'MİN';
    }
  }

  String _getFrequencyText(int targetRepeat) {
    if (targetRepeat == 1) {
      return 'Haftada 1 kez';
    } else if (targetRepeat <= 3) {
      return 'Haftada $targetRepeat kez';
    } else if (targetRepeat == 7) {
      return 'Her gün';
    } else {
      return '$targetRepeat kez/hafta';
    }
  }

  Color _getEnergyColor(int energy) {
    switch (energy) {
      case 1:
        return CupertinoColors.systemGreen;
      case 2:
        return CupertinoColors.systemOrange;
      case 3:
        return CupertinoColors.systemRed;
      default:
        return CupertinoColors.systemGreen;
    }
  }

  IconData _getEnergyIcon(int energy) {
    switch (energy) {
      case 1:
        return CupertinoIcons.circle;
      case 2:
        return CupertinoIcons.circle_fill;
      case 3:
        return CupertinoIcons.scope;
      default:
        return CupertinoIcons.circle;
    }
  }

  String _getEnergyText(int energy) {
    switch (energy) {
      case 1:
        return 'Rahatım';
      case 2:
        return 'Dikkat';
      case 3:
        return 'Tam Odak';
      default:
        return 'Rahatım';
    }
  }
}
