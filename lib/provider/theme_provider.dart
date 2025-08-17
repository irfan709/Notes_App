import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider extends ChangeNotifier {
  bool _isDark = false;

  bool get isDark => _isDark;

  void toggleTheme() async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    _isDark = !_isDark;
    await preferences.setBool('isDark', _isDark);
    notifyListeners();
  }

  Future<void> loadTheme() async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    _isDark = preferences.getBool('isDark') ?? false;
    notifyListeners();
  }
}
