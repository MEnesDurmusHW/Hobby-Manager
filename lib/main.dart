import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import 'views/main_view.dart';
import 'providers/hobby_provider.dart';
import 'providers/event_provider.dart';
import 'providers/task_provider.dart';
import 'providers/theme_provider.dart';

void main() {
  runApp(const HobbyManagerApp());
}

class HobbyManagerApp extends StatelessWidget {
  const HobbyManagerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => HobbyProvider()),
        ChangeNotifierProvider(create: (_) => EventProvider()),
        ChangeNotifierProvider(create: (_) => TaskProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return CupertinoApp(
            title: 'Hobby Manager',
            theme: themeProvider.themeData,
            home: const MainView(),
            debugShowCheckedModeBanner: false,
          );
        },
      ),
    );
  }
}
