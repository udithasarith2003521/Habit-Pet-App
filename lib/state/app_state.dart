import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/dates.dart';
import '../data/storage.dart';
import '../logic/pet_engine.dart';
import '../models/habit.dart';
import '../models/pet.dart';

typedef LevelUp = ({int level, bool evolved});
typedef StarterHabit = ({String name, HabitIcon icon, int colorIndex});

class AppState extends ChangeNotifier {
  AppState(this._storage, {DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  final Storage _storage;
  final DateTime Function() _clock;
  final _random = math.Random();

  Pet? _pet;
  List<Habit> _habits = const [];
  List<Habit> _todayHabits = const [];
  ThemeMode _themeMode = ThemeMode.system;
  String _todayKey = '';

  Pet? get pet => _pet;
  bool get hasPet => _pet != null;
  List<Habit> get habits => _habits;

  /// Habits scheduled for today. Cached so widgets using `select` only
  /// rebuild when it really changes.
  List<Habit> get todayHabits => _todayHabits;
  ThemeMode get themeMode => _themeMode;
  DateTime get now => _clock();

  /// Changes when a new day starts; lets widgets rebuild on day change.
  String get todayKey => _todayKey;

  int get doneToday => _todayHabits.where((h) => h.completions.contains(_todayKey)).length;

  /// -1 when nothing is scheduled today.
  double get todayRatio => _todayHabits.isEmpty ? -1 : doneToday / _todayHabits.length;

  PetMood get mood {
    final p = _pet;
    return p == null ? PetMood.happy : PetEngine.moodFor(p, todayRatio);
  }

  void load() {
    _pet = _storage.loadPet();
    _habits = List.unmodifiable(_storage.loadHabits());
    _themeMode = _storage.loadThemeMode();
    _evaluate();
    _recompute();
  }

  /// Call when the app resumes: a new day may have started.
  void refreshDay() {
    if (dateKey(now) == _todayKey) return;
    _evaluate();
    _recompute();
    notifyListeners();
  }

  void _evaluate() {
    _todayKey = dateKey(now);
    final p = _pet;
    if (p == null) return;
    final next = PetEngine.evaluate(p, _habits, now);
    if (!identical(next, p)) {
      _pet = next;
      _storage.savePet(next);
    }
  }

  void _recompute() {
    final today = now;
    _todayKey = dateKey(today);
    _todayHabits = List.unmodifiable(_habits.where((h) => h.isScheduledOn(today)));
  }

  void _commitHabits(List<Habit> next) {
    _habits = List.unmodifiable(next);
    _storage.saveHabits(_habits);
    _recompute();
    notifyListeners();
  }

  String _newId() =>
      '${now.microsecondsSinceEpoch.toRadixString(36)}${_random.nextInt(1 << 20).toRadixString(36)}';

  // ---------------------------------------------------------------- pet

  Future<void> createPet({
    required String name,
    required int colorIndex,
    List<StarterHabit> starters = const [],
  }) async {
    final today = now;
    final pet = Pet(
      name: name.trim(),
      colorIndex: colorIndex,
      createdAt: today,
      xp: 0,
      health: PetEngine.startingHealth,
      lastEvaluated: dateKey(addDays(today, -1)),
    );
    _pet = pet;
    _habits = List.unmodifiable([
      for (final s in starters)
        Habit(
          id: _newId(),
          name: s.name,
          icon: s.icon,
          colorIndex: s.colorIndex,
          weekdays: Habit.everyDay,
          createdAt: today,
        ),
    ]);
    _recompute();
    notifyListeners();
    await Future.wait([_storage.savePet(pet), _storage.saveHabits(_habits)]);
  }

  void renamePet(String name) {
    final p = _pet;
    if (p == null || name.trim().isEmpty) return;
    _pet = p.copyWith(name: name.trim());
    _storage.savePet(_pet!);
    notifyListeners();
  }

  // ------------------------------------------------------------- habits

  /// Toggles today's completion. Returns level-up info when the pet levels up.
  LevelUp? toggleToday(String habitId) {
    final i = _habits.indexWhere((h) => h.id == habitId);
    if (i < 0) return null;
    final today = now;
    final habit = _habits[i];
    if (!habit.isScheduledOn(today)) return null;
    final wasDone = habit.isDoneOn(today);

    LevelUp? result;
    final p = _pet;
    if (p != null) {
      final delta = wasDone ? -PetEngine.xpPerCompletion : PetEngine.xpPerCompletion;
      final next = p.copyWith(xp: math.max(0, p.xp + delta));
      if (next.level > p.level) {
        result = (level: next.level, evolved: next.stage != p.stage);
      }
      _pet = next;
      _storage.savePet(next);
    }
    _commitHabits([..._habits]..[i] = habit.toggled(today));
    return result;
  }

  void addHabit({
    required String name,
    required HabitIcon icon,
    required int colorIndex,
    required Set<int> weekdays,
  }) {
    _commitHabits([
      ..._habits,
      Habit(
        id: _newId(),
        name: name.trim(),
        icon: icon,
        colorIndex: colorIndex,
        weekdays: weekdays,
        createdAt: now,
      ),
    ]);
  }

  void updateHabit(Habit updated) {
    _commitHabits([for (final h in _habits) h.id == updated.id ? updated : h]);
  }

  void deleteHabit(String id) {
    _commitHabits([for (final h in _habits) if (h.id != id) h]);
  }

  // ----------------------------------------------------------- settings

  void setThemeMode(ThemeMode mode) {
    if (mode == _themeMode) return;
    _themeMode = mode;
    _storage.saveThemeMode(mode);
    notifyListeners();
  }

  Future<void> resetAll() async {
    await _storage.clear();
    _pet = null;
    _habits = const [];
    _themeMode = ThemeMode.system;
    _recompute();
    notifyListeners();
  }
}
