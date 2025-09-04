import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/event_provider.dart';
import '../models/event.dart';
import '../widgets/section_header.dart';

class CalendarPreview extends StatelessWidget {
  const CalendarPreview({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<EventProvider>(
      builder: (context, eventProvider, child) {
        return Container(
          margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: CupertinoColors.systemGrey6,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: SectionHeader(
                  icon: CupertinoIcons.calendar,
                  title: 'Yaklaşan Etkinlikler',
                  iconColor: CupertinoColors.systemGreen,
                  trailing: CupertinoButton(
                    padding: EdgeInsets.zero,
                    child: const Icon(CupertinoIcons.add, size: 20),
                    onPressed: () => _navigateToAddEvent(context),
                  ),
                ),
              ),
              if (eventProvider.upcomingEvents.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(32),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(CupertinoIcons.calendar, size: 48, color: CupertinoColors.systemGrey3),
                        Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Text(
                            'Yaklaşan etkinlik yok',
                            style: TextStyle(fontSize: 16, color: CupertinoColors.systemGrey),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
                  itemCount: eventProvider.upcomingEvents.length > 3
                      ? 3
                      : eventProvider.upcomingEvents.length,
                  separatorBuilder: (context, index) =>
                      const Padding(padding: EdgeInsets.only(top: 8)),
                  itemBuilder: (context, index) {
                    final event = eventProvider.upcomingEvents[index];
                    return EventPreviewItem(event: event);
                  },
                ),
              if (eventProvider.upcomingEvents.length > 3)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Center(
                    child: Text(
                      '+${eventProvider.upcomingEvents.length - 3} daha',
                      style: const TextStyle(color: CupertinoColors.systemGrey, fontSize: 14),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  void _navigateToAddEvent(BuildContext context) {
    // Bu import'u add_edit_event_screen.dart dosyası olmadığı için yoruma alıyorum
    // Navigator.of(context).push(
    //   CupertinoPageRoute(
    //     builder: (context) => const AddEditEventScreen(),
    //   ),
    // );
  }
}

class EventPreviewItem extends StatelessWidget {
  final Event event;

  const EventPreviewItem({super.key, required this.event});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final isToday = _isSameDay(event.dateTime, now);
    final isTomorrow = _isSameDay(event.dateTime, now.add(const Duration(days: 1)));
    final timeUntil = event.dateTime.difference(now);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: CupertinoColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isToday
              ? CupertinoColors.systemOrange.withOpacity(0.3)
              : CupertinoColors.systemGrey4,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: isToday ? CupertinoColors.systemOrange : CupertinoColors.systemGreen,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    DateFormat('dd').format(event.dateTime),
                    style: const TextStyle(
                      color: CupertinoColors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    DateFormat('MMM').format(event.dateTime),
                    style: const TextStyle(
                      color: CupertinoColors.white,
                      fontSize: 10,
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
                Text(
                  event.name,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: isToday ? CupertinoColors.systemOrange : CupertinoColors.label,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Row(
                    children: [
                      Icon(CupertinoIcons.clock, size: 12, color: CupertinoColors.systemGrey),
                      Padding(
                        padding: const EdgeInsets.only(left: 4),
                        child: Text(
                          DateFormat('HH:mm').format(event.dateTime),
                          style: const TextStyle(fontSize: 13, color: CupertinoColors.systemGrey),
                        ),
                      ),
                      if (event.location != null) ...[
                        Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: Text('•', style: TextStyle(color: CupertinoColors.systemGrey2)),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: Icon(
                            CupertinoIcons.location,
                            size: 12,
                            color: CupertinoColors.systemGrey,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 4),
                          child: Expanded(
                            child: Text(
                              event.location!,
                              style: const TextStyle(
                                fontSize: 13,
                                color: CupertinoColors.systemGrey,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (isToday)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: CupertinoColors.systemOrange,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Bugün',
                    style: TextStyle(
                      color: CupertinoColors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                )
              else if (isTomorrow)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: CupertinoColors.systemBlue,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Yarın',
                    style: TextStyle(
                      color: CupertinoColors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                )
              else
                Text(
                  _getTimeUntilText(timeUntil),
                  style: const TextStyle(fontSize: 12, color: CupertinoColors.systemGrey),
                ),
            ],
          ),
        ],
      ),
    );
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  String _getTimeUntilText(Duration timeUntil) {
    if (timeUntil.isNegative) {
      return 'Geçmiş';
    }

    if (timeUntil.inDays > 0) {
      return '${timeUntil.inDays} gün';
    } else if (timeUntil.inHours > 0) {
      return '${timeUntil.inHours} saat';
    } else {
      return '${timeUntil.inMinutes} dk';
    }
  }
}
