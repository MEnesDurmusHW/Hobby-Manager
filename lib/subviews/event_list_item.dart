import 'package:flutter/cupertino.dart';
import 'package:intl/intl.dart';
import '../models/event.dart';

class EventListItem extends StatelessWidget {
  final Event event;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const EventListItem({
    super.key,
    required this.event,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final isToday = _isSameDay(event.dateTime, now);
    final isPast = event.dateTime.isBefore(now);
    final isTomorrow = _isSameDay(event.dateTime, now.add(const Duration(days: 1)));

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isPast 
              ? CupertinoColors.systemGrey6
              : CupertinoColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isToday 
                ? CupertinoColors.systemOrange.withOpacity(0.5)
                : CupertinoColors.systemGrey4,
            width: isToday ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: _getEventColor(isToday, isTomorrow, isPast),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    DateFormat('dd').format(event.dateTime),
                    style: const TextStyle(
                      color: CupertinoColors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    DateFormat('MMM').format(event.dateTime),
                    style: const TextStyle(
                      color: CupertinoColors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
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
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          event.name,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: isPast 
                                ? CupertinoColors.systemGrey
                                : CupertinoColors.label,
                          ),
                        ),
                      ),
                      if (isToday)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: CupertinoColors.systemOrange,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'Bugün',
                            style: TextStyle(
                              color: CupertinoColors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        )
                      else if (isTomorrow)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: CupertinoColors.systemBlue,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'Yarın',
                            style: TextStyle(
                              color: CupertinoColors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Row(
                    children: [
                      Icon(
                        CupertinoIcons.clock,
                        size: 14,
                        color: isPast 
                            ? CupertinoColors.systemGrey3
                            : CupertinoColors.systemGrey,
                      ),
                      Padding(
                        padding: const EdgeInsets.only(left: 4),
                        child: Text(
                          DateFormat('HH:mm').format(event.dateTime),
                          style: TextStyle(
                            fontSize: 13,
                            color: isPast 
                                ? CupertinoColors.systemGrey3
                                : CupertinoColors.systemGrey,
                          ),
                        ),
                      ),
                      if (event.location != null) ...[
                        Padding(
                          padding: const EdgeInsets.only(left: 12),
                          child: Icon(
                            CupertinoIcons.location,
                            size: 14,
                            color: isPast 
                                ? CupertinoColors.systemGrey3
                                : CupertinoColors.systemGrey,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 4),
                          child: Expanded(
                            child: Text(
                              event.location!,
                              style: TextStyle(
                                fontSize: 13,
                                color: isPast 
                                    ? CupertinoColors.systemGrey3
                                    : CupertinoColors.systemGrey,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                      ],
                    ),
                  ),
                  if (event.note != null && event.note!.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        event.note!,
                        style: TextStyle(
                          fontSize: 12,
                          color: isPast 
                              ? CupertinoColors.systemGrey3
                              : CupertinoColors.systemGrey2,
                          fontStyle: FontStyle.italic,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Column(
              children: [
                CupertinoButton(
                  padding: EdgeInsets.zero,
                  alignment: Alignment.center,
                  onPressed: onDelete,
                  child: Icon(
                    CupertinoIcons.delete,
                    size: 18,
                    color: CupertinoColors.systemRed,
                  ),
                ),
                Icon(
                  CupertinoIcons.chevron_right,
                  size: 16,
                  color: CupertinoColors.systemGrey2,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  Color _getEventColor(bool isToday, bool isTomorrow, bool isPast) {
    if (isPast) return CupertinoColors.systemGrey2;
    if (isToday) return CupertinoColors.systemOrange;
    if (isTomorrow) return CupertinoColors.systemBlue;
    return CupertinoColors.systemGreen;
  }
}
