import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleCubit extends Cubit<Locale> {
  LocaleCubit(this._prefs) : super(Locale(_prefs.getString(_key) ?? 'ar'));

  final SharedPreferences _prefs;
  static const _key = 'locale';

  void setLanguage(String code) {
    _prefs.setString(_key, code);
    emit(Locale(code));
  }

  void toggle() => setLanguage(state.languageCode == 'ar' ? 'en' : 'ar');
}
