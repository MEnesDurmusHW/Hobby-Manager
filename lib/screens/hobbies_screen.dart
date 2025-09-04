import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import '../providers/hobby_provider.dart';
import '../models/main_hobby.dart';
import 'add_edit_hobby_screen.dart';
import 'add_edit_event_screen.dart';
import '../subviews/hobby_list_item.dart';
import '../services/navigation_service.dart';

class HobbiesScreen extends StatelessWidget {
  const HobbiesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: const Text('Hobiler'),
        backgroundColor: CupertinoColors.systemBackground,
        border: const Border(bottom: BorderSide(color: CupertinoColors.separator, width: 0.5)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: () => _navigateToAddEvent(context),
              child: const Icon(CupertinoIcons.calendar_badge_plus),
            ),
            CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: () => _navigateToAddHobby(context),
              child: const Icon(CupertinoIcons.add),
            ),
          ],
        ),
      ),
      child: SafeArea(
        child: Consumer<HobbyProvider>(
          builder: (context, hobbyProvider, child) {
            if (hobbyProvider.isLoading) {
              return const Center(child: CupertinoActivityIndicator(radius: 20));
            }

            if (hobbyProvider.hobbies.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      CupertinoIcons.list_bullet,
                      size: 64,
                      color: CupertinoColors.systemGrey,
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 16, bottom: 8),
                      child: Text(
                        'Henüz hobi eklenmemiş',
                        style: TextStyle(fontSize: 18, color: CupertinoColors.systemGrey),
                      ),
                    ),
                    CupertinoButton(
                      onPressed: () => _navigateToAddHobby(context),
                      child: const Text('İlk hobini ekle'),
                    ),
                  ],
                ),
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: hobbyProvider.hobbies.length,
              separatorBuilder: (context, index) =>
                  const Padding(padding: EdgeInsets.symmetric(vertical: 4)),
              itemBuilder: (context, index) {
                final hobby = hobbyProvider.hobbies[index];
                return HobbyListItem(
                  hobby: hobby,
                  onTap: () => _navigateToEditHobby(context, hobby),
                );
              },
            );
          },
        ),
      ),
    );
  }

  void _navigateToAddHobby(BuildContext context) {
    if(Provider.of<HobbyProvider>(context, listen: false).hobbies.length >= 5) {
      NavigationService.showErrorAlert(
        context: context,
        message: 'Maksimum 5 ana hobi oluşturabilirsiniz',
      );
      return;
    }
    NavigationService.showModalPopup(
      context: context,
      child: const AddEditHobbyScreen(),
    );
  }

  void _navigateToEditHobby(BuildContext context, MainHobby hobby) {
    NavigationService.showFullScreenModal(
      context: context,
      child: AddEditHobbyScreen(hobby: hobby),
    );
  }

  void _navigateToAddEvent(BuildContext context) {
    NavigationService.showFullScreenModal(
      context: context,
      child: const AddEditEventScreen(),
    );
  }
}
