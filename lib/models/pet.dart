import 'package:flutter/foundation.dart';

enum PetMood {
  ecstatic('Over the moon!', 'Every habit done today. You are amazing!'),
  happy('Feeling great', 'Keep the streak going.'),
  okay('Doing alright', 'A few more habits would cheer me up.'),
  sad('Missing you', 'Complete a habit to lift my mood.'),
  sick('Not feeling well', 'Help me get better by getting back on track.');

  const PetMood(this.title, this.message);

  final String title;
  final String message;
}

enum PetStage {
  baby('Baby'),
  junior('Junior'),
  adult('Adult');

  const PetStage(this.label);

  final String label;
}

@immutable
class Pet {
  const Pet({
    required this.name,
    required this.colorIndex,
    required this.createdAt,
    required this.xp,
    required this.health,
    required this.lastEvaluated,
  });

  static const maxHealth = 100;

  final String name;
  final int colorIndex;
  final DateTime createdAt;
  final int xp;

  /// 0 – 100. Rises on good days and falls on missed days.
  final int health;

  /// Date key of the last full day whose habits were applied to [health].
  final String lastEvaluated;

  /// Total XP required to reach [level]. L1 = 0, L2 = 100, L3 = 300, L4 = 600 …
  static int xpForLevel(int level) => 50 * (level - 1) * level;

  static PetStage stageForLevel(int level) => level >= 6
      ? PetStage.adult
      : level >= 3
          ? PetStage.junior
          : PetStage.baby;

  int get level {
    var l = 1;
    while (xp >= xpForLevel(l + 1)) {
      l++;
    }
    return l;
  }

  PetStage get stage => stageForLevel(level);
  int get xpIntoLevel => xp - xpForLevel(level);
  int get xpNeededForNext => xpForLevel(level + 1) - xpForLevel(level);
  double get levelProgress => xpIntoLevel / xpNeededForNext;

  Pet copyWith({String? name, int? colorIndex, int? xp, int? health, String? lastEvaluated}) => Pet(
        name: name ?? this.name,
        colorIndex: colorIndex ?? this.colorIndex,
        createdAt: createdAt,
        xp: xp ?? this.xp,
        health: health ?? this.health,
        lastEvaluated: lastEvaluated ?? this.lastEvaluated,
      );

  Map<String, Object?> toJson() => {
        'name': name,
        'color': colorIndex,
        'created': createdAt.toIso8601String(),
        'xp': xp,
        'health': health,
        'evaluated': lastEvaluated,
      };

  factory Pet.fromJson(Map<String, dynamic> json) => Pet(
        name: json['name'] as String,
        colorIndex: (json['color'] as num?)?.toInt() ?? 0,
        createdAt: DateTime.parse(json['created'] as String),
        xp: (json['xp'] as num?)?.toInt() ?? 0,
        health: (json['health'] as num?)?.toInt() ?? 70,
        lastEvaluated: json['evaluated'] as String,
      );
}
