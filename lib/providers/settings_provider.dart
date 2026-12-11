import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsProvider extends ChangeNotifier {
  SettingsProvider(this._prefs)
      : _dark = _prefs.getBool('dark') ?? false,
        _focus = _prefs.getInt('focus') ?? 25,
        _break = _prefs.getInt('break') ?? 5;

  final SharedPreferences _prefs;
  bool _dark;
  int _focus;
  int _break;

  bool get dark => _dark;
  ThemeMode get themeMode => _dark ? ThemeMode.dark : ThemeMode.light;
  int get focusMinutes => _focus;
  int get breakMinutes => _break;

  void setDark(bool v) {
    _dark = v;
    _prefs.setBool('dark', v);
    notifyListeners();
  }

  void setFocus(int v) {
    _focus = v;
    _prefs.setInt('focus', v);
    notifyListeners();
  }

  void setBreak(int v) {
    _break = v;
    _prefs.setInt('break', v);
    notifyListeners();
  }
}
