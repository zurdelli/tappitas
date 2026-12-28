import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tappitas/data/cap_query.dart';

/// Preferences of the user, kept between sessions.
class SettingsProvider extends ChangeNotifier {
  SettingsProvider(this._prefs);

  final SharedPreferences _prefs;

  ThemeMode get themeMode =>
      ThemeMode.values.asNameMap()[_prefs.getString('themeMode')] ??
      ThemeMode.system;
  set themeMode(ThemeMode value) {
    _prefs.setString('themeMode', value.name);
    notifyListeners();
  }

  SortOrder get sortOrder =>
      SortOrder.values.asNameMap()[_prefs.getString('sortOrder')] ??
      SortOrder.brewery;
  set sortOrder(SortOrder value) {
    _prefs.setString('sortOrder', value.name);
    notifyListeners();
  }

  bool get showAsList => _prefs.getBool('showAsList') ?? false;
  set showAsList(bool value) {
    _prefs.setBool('showAsList', value);
    notifyListeners();
  }

  /// Whether the photos saved by old versions have already been reduced.
  bool get photosReduced => _prefs.getBool('photosReduced') ?? false;
  set photosReduced(bool value) => _prefs.setBool('photosReduced', value);
}
