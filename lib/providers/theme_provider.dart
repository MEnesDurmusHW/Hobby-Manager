import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';

class ThemeProvider extends ChangeNotifier {
  bool _isDarkMode = false;

  bool get isDarkMode => _isDarkMode;

  Brightness get brightness => _isDarkMode ? Brightness.dark : Brightness.light;

  CupertinoThemeData get themeData => CupertinoThemeData(
    brightness: brightness,
    primaryColor: CupertinoColors.systemBlue,
    scaffoldBackgroundColor: _isDarkMode 
        ? CupertinoColors.systemGroupedBackground.darkColor 
        : CupertinoColors.systemGroupedBackground,
    barBackgroundColor: _isDarkMode 
        ? CupertinoColors.systemGroupedBackground.darkColor
        : CupertinoColors.systemGroupedBackground,
    textTheme: CupertinoTextThemeData(
      primaryColor: _isDarkMode ? CupertinoColors.label.darkColor : CupertinoColors.label,
      textStyle: TextStyle(
        color: _isDarkMode ? CupertinoColors.label.darkColor : CupertinoColors.label,
      ),
    ),
  );

  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    
    // Sistem navigation bar ve status bar'ı güncelle
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarBrightness: _isDarkMode ? Brightness.dark : Brightness.light,
        statusBarIconBrightness: _isDarkMode ? Brightness.light : Brightness.dark,
        systemNavigationBarColor: _isDarkMode 
            ? CupertinoColors.black.color
            : CupertinoColors.systemBackground.color,
        systemNavigationBarIconBrightness: _isDarkMode ? Brightness.light : Brightness.dark,
      ),
    );
    
    notifyListeners();
  }

  void setDarkMode(bool isDark) {
    if (_isDarkMode != isDark) {
      toggleTheme();
    }
  }
}
