import 'package:shared_preferences/shared_preferences.dart';

class SettingsStorage {
  static const _languageKey = 'language';
  static const _sortKey = 'loan_sort';

  final SharedPreferences _prefs;
  SettingsStorage(this._prefs);

  String get language => _prefs.getString(_languageKey) ?? 'English';
  Future<void> setLanguage(String value) =>
      _prefs.setString(_languageKey, value);

  String get sortName => _prefs.getString(_sortKey) ?? 'dueDate';
  Future<void> setSortName(String value) =>
      _prefs.setString(_sortKey, value);
}