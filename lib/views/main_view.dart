import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import '../providers/hobby_provider.dart';
import '../providers/event_provider.dart';
import '../providers/task_provider.dart';
import 'home_view.dart';
import '../screens/hobbies_screen.dart';
import '../screens/events_screen.dart';
import '../screens/reports_screen.dart';
import 'settings_view.dart';

class MainView extends StatefulWidget {
  const MainView({super.key});

  @override
  State<MainView> createState() => _MainViewState();
}

class _MainViewState extends State<MainView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    final hobbyProvider = Provider.of<HobbyProvider>(context, listen: false);
    final eventProvider = Provider.of<EventProvider>(context, listen: false);
    final taskProvider = Provider.of<TaskProvider>(context, listen: false);

    await Future.wait([
      hobbyProvider.loadHobbies(),
      eventProvider.loadEvents(),
      taskProvider.loadTasks(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoTabScaffold(
      tabBar: CupertinoTabBar(
        backgroundColor: CupertinoColors.systemBackground,
        border: const Border(top: BorderSide(color: CupertinoColors.separator, width: 0.5)),
        items: const [
          BottomNavigationBarItem(icon: Icon(CupertinoIcons.home), label: 'Ana Sayfa'),
          BottomNavigationBarItem(icon: Icon(CupertinoIcons.list_bullet), label: 'Hobiler'),
          BottomNavigationBarItem(icon: Icon(CupertinoIcons.calendar), label: 'Etkinlikler'),
          BottomNavigationBarItem(icon: Icon(CupertinoIcons.chart_bar), label: 'Raporlar'),
          BottomNavigationBarItem(icon: Icon(CupertinoIcons.gear), label: 'Ayarlar'),
        ],
      ),
      tabBuilder: (context, index) {
        switch (index) {
          case 0:
            return const HomeView();
          case 1:
            return const HobbiesScreen();
          case 2:
            return const EventsScreen();
          case 3:
            return const ReportsScreen();
          case 4:
            return const SettingsView();
          default:
            return const HomeView();
        }
      },
    );
  }
}
