import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/section_header.dart';

class SettingsView extends StatelessWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      backgroundColor: CupertinoColors.systemGroupedBackground.resolveFrom(context),
      navigationBar: const CupertinoNavigationBar(
        middle: Text('Ayarlar'),
        border: Border(
          bottom: BorderSide(
            color: CupertinoColors.separator,
            width: 0.5,
          ),
        ),
      ),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Görünüm Ayarları
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 16, bottom: 8),
                  child: SectionHeader(
                    icon: CupertinoIcons.paintbrush,
                    title: 'Görünüm',
                    iconColor: CupertinoColors.systemPurple,
                  ),
                ),
                CupertinoListSection.insetGrouped(
                  margin: EdgeInsets.zero,
                  children: [
                    Consumer<ThemeProvider>(
                      builder: (context, themeProvider, child) {
                        return CupertinoListTile(
                          leading: const Icon(CupertinoIcons.moon),
                          title: const Text('Karanlık Mod'),
                          trailing: CupertinoSwitch(
                            value: themeProvider.isDarkMode,
                            onChanged: (value) {
                              themeProvider.toggleTheme();
                            },
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Hesap Ayarları
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 16, bottom: 8),
                  child: SectionHeader(
                    icon: CupertinoIcons.person,
                    title: 'Hesap',
                    iconColor: CupertinoColors.systemBlue,
                  ),
                ),
                CupertinoListSection.insetGrouped(
                  margin: EdgeInsets.zero,
                  children: [
                    CupertinoListTile(
                      leading: const Icon(CupertinoIcons.profile_circled),
                      title: const Text('Profil Ayarları'),
                      trailing: const CupertinoListTileChevron(),
                      onTap: () => _navigateToProfile(context),
                    ),
                    CupertinoListTile(
                      leading: const Icon(CupertinoIcons.bell),
                      title: const Text('Bildirim Ayarları'),
                      trailing: const CupertinoListTileChevron(),
                      onTap: () => _navigateToNotifications(context),
                    ),
                    CupertinoListTile(
                      leading: const Icon(CupertinoIcons.cloud),
                      title: const Text('Yedekleme & Senkronizasyon'),
                      trailing: const CupertinoListTileChevron(),
                      onTap: () => _navigateToBackup(context),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Uygulama Ayarları
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 16, bottom: 8),
                  child: SectionHeader(
                    icon: CupertinoIcons.gear,
                    title: 'Uygulama',
                    iconColor: CupertinoColors.systemGrey,
                  ),
                ),
                CupertinoListSection.insetGrouped(
                  margin: EdgeInsets.zero,
                  children: [
                    CupertinoListTile(
                      leading: const Icon(CupertinoIcons.info),
                      title: const Text('Hakkında'),
                      trailing: const CupertinoListTileChevron(),
                      onTap: () => _showAboutDialog(context),
                    ),
                    CupertinoListTile(
                      leading: const Icon(CupertinoIcons.question),
                      title: const Text('Yardım & Destek'),
                      trailing: const CupertinoListTileChevron(),
                      onTap: () => _navigateToHelp(context),
                    ),
                    CupertinoListTile(
                      leading: const Icon(CupertinoIcons.doc_text),
                      title: const Text('Gizlilik Politikası'),
                      trailing: const CupertinoListTileChevron(),
                      onTap: () => _navigateToPrivacy(context),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }


  void _navigateToProfile(BuildContext context) {
    _showComingSoonDialog(context, 'Profil Ayarları');
  }

  void _navigateToNotifications(BuildContext context) {
    _showComingSoonDialog(context, 'Bildirim Ayarları');
  }

  void _navigateToBackup(BuildContext context) {
    _showComingSoonDialog(context, 'Yedekleme & Senkronizasyon');
  }

  void _navigateToHelp(BuildContext context) {
    _showComingSoonDialog(context, 'Yardım & Destek');
  }

  void _navigateToPrivacy(BuildContext context) {
    _showComingSoonDialog(context, 'Gizlilik Politikası');
  }

  void _showAboutDialog(BuildContext context) {
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Hobby Manager'),
        content: const Text(
          'Versiyon 1.0.0\n\n'
          'Hobilerini takip et, hedeflerini gerçekleştir!\n\n'
          '© 2024 Hobby Manager',
        ),
        actions: [
          CupertinoDialogAction(
            child: const Text('Tamam'),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }

  void _showComingSoonDialog(BuildContext context, String feature) {
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: Text(feature),
        content: const Text('Bu özellik yakında gelecek!'),
        actions: [
          CupertinoDialogAction(
            child: const Text('Tamam'),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}
