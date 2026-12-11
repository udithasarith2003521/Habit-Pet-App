import 'package:material_ui/material_ui.dart';

import '../core/dates.dart';

/// Icons are stored by name (not code point) so Flutter can tree-shake the
/// icon font in release builds.
enum HabitIcon {
  water(Icons.water_drop_rounded, 'Water'),
  read(Icons.menu_book_rounded, 'Read'),
  run(Icons.directions_run_rounded, 'Run'),
  workout(Icons.fitness_center_rounded, 'Workout'),
  meditate(Icons.self_improvement_rounded, 'Meditate'),
  sleep(Icons.bedtime_rounded, 'Sleep'),
  eat(Icons.restaurant_rounded, 'Eat well'),
  study(Icons.school_rounded, 'Study'),
  code(Icons.code_rounded, 'Code'),
  music(Icons.music_note_rounded, 'Music'),
  walk(Icons.directions_walk_rounded, 'Walk'),
  clean(Icons.cleaning_services_rounded, 'Clean'),
  money(Icons.savings_rounded, 'Save'),
  mindful(Icons.spa_rounded, 'Mindful'),
  care(Icons.favorite_rounded, 'Self-care'),
  morning(Icons.wb_sunny_rounded, 'Morning');

  const HabitIcon(this.icon, this.label);

  final IconData icon;
  final String label;

  static HabitIcon fromName(String? name) =>
      HabitIcon.values.firstWhere((e) => e.name == name, orElse: () => HabitIcon.care);
}

@immutable
class Habit {
  const Habit({
    required this.id,
    required this.name,
    required this.icon,
    required this.colorIndex,
    required this.weekdays,
    required this.createdAt,
    this.completions = const {},
  });

  static const everyDay = {1, 2, 3, 4, 5, 6, 7};

  final String id;
  final String name;
  final HabitIcon icon;
  final int colorIndex;

  /// ISO weekdays the habit is scheduled on (1 = Monday … 7 = Sunday).
  final Set<int> weekdays;
  final DateTime createdAt;

  /// Date keys (yyyy-MM-dd) of days the habit was completed.
  final Set<String> completions;

  bool isScheduledOn(DateTime day) =>
      weekdays.contains(day.weekday) && !dateOnly(day).isBefore(dateOnly(createdAt));

  bool isDoneOn(DateTime day) => completions.contains(dateKey(day));

  Habit toggled(DateTime day) {
    final key = dateKey(day);
    final next = Set<String>.of(completions);
    if (!next.remove(key)) next.add(key);
    return copyWith(completions: next);
  }

  Habit copyWith({
    String? name,
    HabitIcon? icon,
    int? colorIndex,
    Set<int>? weekdays,
    Set<String>? completions,
  }) =>
      Habit(
        id: id,
        name: name ?? this.name,
        icon: icon ?? this.icon,
        colorIndex: colorIndex ?? this.colorIndex,
        weekdays: weekdays ?? this.weekdays,
        createdAt: createdAt,
        completions: completions ?? this.completions,
      );

  Map<String, Object?> toJson() => {
        'id': id,
        'name': name,
        'icon': icon.name,
        'color': colorIndex,
        'days': weekdays.toList()..sort(),
        'created': createdAt.toIso8601String(),
        'done': completions.toList(),
      };

  factory Habit.fromJson(Map<String, dynamic> json) => Habit(
        id: json['id'] as String,
        name: json['name'] as String,
        icon: HabitIcon.fromName(json['icon'] as String?),
        colorIndex: (json['color'] as num?)?.toInt() ?? 0,
        weekdays: ((json['days'] as List?) ?? const [])
            .map((e) => (e as num).toInt())
            .toSet(),
        createdAt: DateTime.parse(json['created'] as String),
        completions: ((json['done'] as List?) ?? const []).cast<String>().toSet(),
      );
}
