import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import '../providers/event_provider.dart';
import '../models/event.dart';
import 'add_edit_event_screen.dart';
import '../subviews/event_list_item.dart';
import '../services/navigation_service.dart';

class EventsScreen extends StatelessWidget {
  const EventsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: const Text('Etkinlikler'),
        backgroundColor: CupertinoColors.systemBackground,
        border: const Border(
          bottom: BorderSide(
            color: CupertinoColors.separator,
            width: 0.5,
          ),
        ),
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () => _navigateToAddEvent(context),
          child: const Icon(CupertinoIcons.add),
        ),
      ),
      child: SafeArea(
        child: Consumer<EventProvider>(
          builder: (context, eventProvider, child) {
            if (eventProvider.isLoading) {
              return const Center(
                child: CupertinoActivityIndicator(radius: 20),
              );
            }

            if (eventProvider.events.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      CupertinoIcons.calendar,
                      size: 64,
                      color: CupertinoColors.systemGrey,
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 16, bottom: 8),
                      child: Text(
                        'Henüz etkinlik eklenmemiş',
                        style: TextStyle(
                          fontSize: 18,
                          color: CupertinoColors.systemGrey,
                        ),
                      ),
                    ),
                    CupertinoButton(
                      onPressed: () => _navigateToAddEvent(context),
                      child: const Text('İlk etkinliğini ekle'),
                    ),
                  ],
                ),
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: eventProvider.events.length,
              separatorBuilder: (context, index) => const Padding(
                padding: EdgeInsets.symmetric(vertical: 4),
              ),
              itemBuilder: (context, index) {
                final event = eventProvider.events[index];
                return EventListItem(
                  event: event,
                  onTap: () => _navigateToEditEvent(context, event),
                  onDelete: () => _showDeleteConfirmation(context, event),
                );
              },
            );
          },
        ),
      ),
    );
  }

  void _navigateToAddEvent(BuildContext context) {
    NavigationService.showFullScreenModal(
      context: context,
      child: const AddEditEventScreen(),
    );
  }

  void _navigateToEditEvent(BuildContext context, Event event) {
    NavigationService.showFullScreenModal(
      context: context,
      child: AddEditEventScreen(event: event),
    );
  }

  void _showDeleteConfirmation(BuildContext context, Event event) async {
    final confirmed = await NavigationService.showConfirmationDialog(
      context: context,
      title: 'Etkinlik Sil',
      message: '${event.name} etkinliğini silmek istediğinize emin misiniz?',
      confirmText: 'Sil',
      cancelText: 'İptal',
      isDestructive: true,
    );

    if (confirmed) {
      try {
        await Provider.of<EventProvider>(context, listen: false)
            .deleteEvent(event.id!);
        
        if (context.mounted) {
          NavigationService.showSuccessAlert(
            context: context,
            message: 'Etkinlik silindi',
          );
        }
      } catch (e) {
        if (context.mounted) {
          NavigationService.showErrorAlert(
            context: context,
            message: 'Etkinlik silinirken hata oluştu',
          );
        }
      }
    }
  }

}
