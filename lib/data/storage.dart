import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/habit.dart';
import '../models/pet.dart';

/// Local persistence. All data stays on the device.
class Storage {
  Storage._(this._prefs);

  static Future<Storage> open() async => Storage._(await SharedPreferences.getInstance());

  final SharedPreferences _prefs;

  static const _kPet = 'pet.v1';
  static const _kHabits = 'habits.v1';
  static const _kTheme = 'theme.v1';

  Pet? loadPet() {
    final raw = _prefs.getString(_kPet);
    if (raw == null) return null;
    try {
      return Pet.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  List<Habit> loadHabits() {
    final raw = _prefs.getString(_kHabits);
    if (raw == null) return const [];
    try {
      return (jsonDecode(raw) as List)
          .map((e) => Habit.fromJson(e as Map<String, dynamic>))
          .toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  ThemeMode loadThemeMode() {
    final raw = _prefs.getString(_kTheme);
    return ThemeMode.values.firstWhere((m) => m.name == raw, orElse: () => ThemeMode.system);
  }

  Future<void> savePet(Pet pet) => _prefs.setString(_kPet, jsonEncode(pet.toJson()));

  Future<void> saveHabits(List<Habit> habits) =>
      _prefs.setString(_kHabits, jsonEncode(habits.map((h) => h.toJson()).toList()));

  Future<void> saveThemeMode(ThemeMode mode) => _prefs.setString(_kTheme, mode.name);

  Future<void> clear() => _prefs.clear();
}
