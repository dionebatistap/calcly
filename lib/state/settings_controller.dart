import 'package:flutter/material.dart';

import '../data/settings_repository.dart';

class SettingsController extends ChangeNotifier {
  SettingsController(this._repo);

  static const _themeKey = 'theme_mode';

  final SettingsRepository _repo;
  ThemeMode _themeMode = ThemeMode.system;

  ThemeMode get themeMode => _themeMode;

  Future<void> load() async {
    try {
      final v = await _repo.get(_themeKey);
      _themeMode = ThemeMode.values.firstWhere(
        (m) => m.name == v,
        orElse: () => ThemeMode.system,
      );
    } catch (e) {
      debugPrint('Falha ao carregar configurações: $e');
    }
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    try {
      await _repo.set(_themeKey, mode.name);
    } catch (e) {
      debugPrint('Falha ao salvar tema: $e');
    }
  }
}
