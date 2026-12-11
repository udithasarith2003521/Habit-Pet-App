import 'package:flutter_test/flutter_test.dart';
import 'package:habit_pet/core/dates.dart';
import 'package:habit_pet/logic/pet_engine.dart';
import 'package:habit_pet/models/habit.dart';
import 'package:habit_pet/models/pet.dart';

Habit _habit({required DateTime created, Set<String> done = const {}, Set<int> days = Habit.everyDay}) => Habit(
      id: 'h',
      name: 'Test',
      icon: HabitIcon.water,
      colorIndex: 0,
      weekdays: days,
      createdAt: created,
      completions: done,
    );

Pet _pet({int health = 70, int xp = 0, required String evaluated}) => Pet(
      name: 'Mochi',
      colorIndex: 0,
      createdAt: DateTime(2026, 1, 1),
      xp: xp,
      health: health,
      lastEvaluated: evaluated,
    );

void main() {
  final now = DateTime(2026, 12, 10, 9); // Thursday

  group('levels', () {
    test('xp thresholds', () {
      expect(_pet(xp: 0, evaluated: '2026-12-09').level, 1);
      expect(_pet(xp: 99, evaluated: '2026-12-09').level, 1);
      expect(_pet(xp: 100, evaluated: '2026-12-09').level, 2);
      expect(_pet(xp: 300, evaluated: '2026-12-09').level, 3);
      expect(_pet(xp: 300, evaluated: '2026-12-09').stage, PetStage.junior);
      expect(_pet(xp: Pet.xpForLevel(6), evaluated: '2026-12-09').stage, PetStage.adult);
    });
  });

  group('evaluate', () {
    test('no change when already evaluated through yesterday', () {
      final pet = _pet(evaluated: '2026-12-09');
      expect(identical(PetEngine.evaluate(pet, const [], now), pet), isTrue);
    });

    test('missed days reduce health, perfect days increase it', () {
      final h = _habit(created: DateTime(2026, 12, 1), done: {'2026-12-07'});
      // Evaluates Dec 7 (done: +10), Dec 8 (missed: -10), Dec 9 (missed: -10).
      final pet = PetEngine.evaluate(_pet(evaluated: '2026-12-06'), [h], now);
      expect(pet.health, 60);
      expect(pet.lastEvaluated, '2026-12-09');
    });

    test('health is clamped', () {
      final h = _habit(created: DateTime(2026, 1, 1));
      final pet = PetEngine.evaluate(_pet(health: 5, evaluated: '2026-11-01'), [h], now);
      expect(pet.health, 0);
    });
  });

  group('streaks', () {
    test('unfinished today does not break the streak', () {
      final h = _habit(created: DateTime(2026, 12, 1), done: {'2026-12-07', '2026-12-08', '2026-12-09'});
      expect(PetEngine.currentStreak(h, now), 3);
      expect(PetEngine.currentStreak(h.toggled(now), now), 4);
    });

    test('unscheduled days are skipped', () {
      // Weekdays only. Dec 5-6 2026 are Sat/Sun.
      final h = _habit(
        created: DateTime(2026, 12, 1),
        days: const {1, 2, 3, 4, 5},
        done: {'2026-12-04', '2026-12-07', '2026-12-08', '2026-12-09'},
      );
      expect(PetEngine.currentStreak(h, now), 4);
    });

    test('best streak', () {
      final h = _habit(
        created: DateTime(2026, 12, 1),
        done: {'2026-12-01', '2026-12-02', '2026-12-03', '2026-12-05', '2026-12-06'},
      );
      expect(PetEngine.bestStreak(h, now), 3);
    });
  });

  test('mood', () {
    expect(PetEngine.moodFor(_pet(health: 10, evaluated: ''), 1), PetMood.sick);
    expect(PetEngine.moodFor(_pet(health: 70, evaluated: ''), 1), PetMood.ecstatic);
    expect(PetEngine.moodFor(_pet(health: 70, evaluated: ''), 0), PetMood.happy);
    expect(PetEngine.moodFor(_pet(health: 30, evaluated: ''), 0), PetMood.sad);
  });

  test('heatmap shape', () {
    final cells = PetEngine.heatmap([_habit(created: DateTime(2026, 12, 1))], now, weeks: 4);
    expect(cells.length, 28);
    // Thursday of the last week is today; Fri-Sun are in the future.
    expect(cells.sublist(25), [null, null, null]);
    expect(cells[24], 0);
  });

  test('date keys', () {
    expect(dateKey(DateTime(2026, 3, 7)), '2026-03-07');
    expect(parseDateKey('2026-03-07'), DateTime(2026, 3, 7));
  });
}
