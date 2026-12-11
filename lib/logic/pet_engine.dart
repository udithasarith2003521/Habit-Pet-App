import '../core/dates.dart';
import '../models/habit.dart';
import '../models/pet.dart';

/// Pure game rules. No Flutter or storage dependencies, so it is easy to test.
abstract final class PetEngine {
  static const xpPerCompletion = 10;
  static const startingHealth = 70;
  static const _maxCatchUpDays = 90;
  static const _maxHistoryDays = 730;

  /// Share of scheduled habits done on [day], or -1 when nothing was scheduled.
  static double dayRatio(List<Habit> habits, DateTime day) {
    var scheduled = 0;
    var done = 0;
    for (final h in habits) {
      if (h.isScheduledOn(day)) {
        scheduled++;
        if (h.isDoneOn(day)) done++;
      }
    }
    return scheduled == 0 ? -1 : done / scheduled;
  }

  /// Full day: +10, half: 0, nothing: -10, rest day: +2.
  static int healthDelta(double ratio) => ratio < 0 ? 2 : (20 * ratio - 10).round();

  /// Applies every finished day since [Pet.lastEvaluated] to the pet's health.
  /// Returns the same instance when nothing changed.
  static Pet evaluate(Pet pet, List<Habit> habits, DateTime now) {
    final today = dateOnly(now);
    var cursor = addDays(parseDateKey(pet.lastEvaluated), 1);
    final earliest = addDays(today, -_maxCatchUpDays);
    if (cursor.isBefore(earliest)) cursor = earliest;
    if (!cursor.isBefore(today)) return pet;

    var health = pet.health;
    while (cursor.isBefore(today)) {
      health = (health + healthDelta(dayRatio(habits, cursor))).clamp(0, Pet.maxHealth).toInt();
      cursor = addDays(cursor, 1);
    }
    return pet.copyWith(health: health, lastEvaluated: dateKey(addDays(today, -1)));
  }

  static PetMood moodFor(Pet pet, double todayRatio) {
    if (pet.health <= 15) return PetMood.sick;
    if (todayRatio >= 1 && pet.health >= 30) return PetMood.ecstatic;
    final effective = pet.health + (todayRatio > 0 ? todayRatio * 20 : 0);
    if (effective >= 70) return PetMood.happy;
    if (effective >= 40) return PetMood.okay;
    return PetMood.sad;
  }

  /// Consecutive scheduled days completed, ending today. An unfinished
  /// today does not break the streak (the day isn't over yet).
  static int currentStreak(Habit habit, DateTime now) {
    final today = dateOnly(now);
    var streak = 0;
    if (habit.isScheduledOn(today) && habit.isDoneOn(today)) streak++;
    var day = addDays(today, -1);
    final created = dateOnly(habit.createdAt);
    for (var i = 0; i < _maxHistoryDays && !day.isBefore(created); i++) {
      if (habit.isScheduledOn(day)) {
        if (!habit.isDoneOn(day)) break;
        streak++;
      }
      day = addDays(day, -1);
    }
    return streak;
  }

  static int bestStreak(Habit habit, DateTime now) {
    final today = dateOnly(now);
    var day = dateOnly(habit.createdAt);
    final earliest = addDays(today, -_maxHistoryDays);
    if (day.isBefore(earliest)) day = earliest;
    var best = 0;
    var run = 0;
    while (!day.isAfter(today)) {
      if (habit.isScheduledOn(day)) {
        if (habit.isDoneOn(day)) {
          run++;
          if (run > best) best = run;
        } else if (!isSameDay(day, today)) {
          run = 0;
        }
      }
      day = addDays(day, 1);
    }
    return best;
  }

  /// Completed / scheduled over the last [days] days (including today).
  static double completionRate(List<Habit> habits, DateTime now, {int days = 30}) {
    final today = dateOnly(now);
    var scheduled = 0;
    var done = 0;
    for (final h in habits) {
      for (var i = 0; i < days; i++) {
        final d = addDays(today, -i);
        if (h.isScheduledOn(d)) {
          final isDone = h.isDoneOn(d);
          // Don't penalise today until it's over.
          if (i == 0 && !isDone) continue;
          scheduled++;
          if (isDone) done++;
        }
      }
    }
    return scheduled == 0 ? 0 : done / scheduled;
  }

  static int totalCompletions(List<Habit> habits) =>
      habits.fold(0, (sum, h) => sum + h.completions.length);

  /// Daily ratios for the last [weeks] calendar weeks (Mon–Sun), column-major:
  /// index = week * 7 + (weekday - 1). Future days are `null`.
  static List<double?> heatmap(List<Habit> habits, DateTime now, {int weeks = 12}) {
    final today = dateOnly(now);
    final monday = addDays(today, -(today.weekday - 1));
    final start = addDays(monday, -7 * (weeks - 1));
    return List<double?>.generate(weeks * 7, (i) {
      final d = addDays(start, i);
      return d.isAfter(today) ? null : dayRatio(habits, d);
    }, growable: false);
  }
}
