import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit(this._prefs) : super(_read(_prefs));

  final SharedPreferences _prefs;
  static const _key = 'theme_mode';

  static ThemeMode _read(SharedPreferences p) =>
      p.getString(_key) == 'dark' ? ThemeMode.dark : ThemeMode.light;

  void setDark(bool dark) {
    _prefs.setString(_key, dark ? 'dark' : 'light');
    emit(dark ? ThemeMode.dark : ThemeMode.light);
  }

  void toggle() => setDark(state != ThemeMode.dark);
}
