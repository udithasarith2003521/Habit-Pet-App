import 'package:flutter_test/flutter_test.dart';
import 'package:habit_pet/data/storage.dart';
import 'package:habit_pet/models/habit.dart';
import 'package:habit_pet/state/app_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late DateTime clock;

  Future<AppState> freshState() async {
    final state = AppState(await Storage.open(), clock: () => clock)..load();
    return state;
  }

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    clock = DateTime(2026, 12, 10, 9);
  });

  test('create pet with starter habits and persist', () async {
    final state = await freshState();
    await state.createPet(
      name: ' Mochi ',
      colorIndex: 2,
      starters: const [(name: 'Water', icon: HabitIcon.water, colorIndex: 0)],
    );
    expect(state.pet!.name, 'Mochi');
    expect(state.todayHabits.length, 1);

    final reloaded = await freshState();
    expect(reloaded.pet!.name, 'Mochi');
    expect(reloaded.habits.single.name, 'Water');
  });

  test('toggling gives and removes xp', () async {
    final state = await freshState();
    await state.createPet(
      name: 'Mochi',
      colorIndex: 0,
      starters: const [(name: 'Water', icon: HabitIcon.water, colorIndex: 0)],
    );
    final id = state.habits.single.id;
    state.toggleToday(id);
    expect(state.pet!.xp, 10);
    expect(state.doneToday, 1);
    expect(state.todayRatio, 1);
    state.toggleToday(id);
    expect(state.pet!.xp, 0);
    expect(state.doneToday, 0);
  });

  test('new day applies missed habits to health', () async {
    final state = await freshState();
    await state.createPet(
      name: 'Mochi',
      colorIndex: 0,
      starters: const [(name: 'Water', icon: HabitIcon.water, colorIndex: 0)],
    );
    final start = state.pet!.health;
    clock = DateTime(2026, 12, 12, 9); // Two days later, nothing done.
    state.refreshDay();
    expect(state.pet!.health, start - 20);
  });
}
