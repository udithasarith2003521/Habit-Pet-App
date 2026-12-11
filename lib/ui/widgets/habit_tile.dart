import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../models/habit.dart';
import '../theme.dart';
import 'common.dart';

class HabitTile extends StatelessWidget {
  const HabitTile({
    super.key,
    required this.habit,
    required this.done,
    required this.streak,
    required this.onToggle,
    required this.onEdit,
  });

  final Habit habit;
  final bool done;
  final int streak;
  final VoidCallback onToggle;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final color = AppColors.habit(habit.colorIndex);
    final text = context.textStyles;

    return Semantics(
      checked: done,
      label: habit.name,
      child: Card(
        child: InkWell(
          onTap: () {
            HapticFeedback.selectionClick();
            onToggle();
          },
          onLongPress: onEdit,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 10, 14),
            child: Row(
              children: [
                IconBadge(icon: habit.icon.icon, color: color, filled: done),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 200),
                        style: text.titleMedium!.copyWith(
                          color: done ? context.mutedText : context.colors.onSurface,
                          decoration: done ? TextDecoration.lineThrough : TextDecoration.none,
                          decorationColor: context.mutedText,
                        ),
                        child: Text(habit.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.local_fire_department_rounded,
                            size: 15,
                            color: streak > 0 ? AppColors.streak : context.mutedText,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            streak > 0 ? '$streak day streak' : 'Start a streak today',
                            style: text.bodySmall?.copyWith(color: context.mutedText),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Edit habit',
                  onPressed: onEdit,
                  icon: Icon(Icons.more_horiz_rounded, color: context.mutedText),
                ),
                _CheckCircle(done: done, color: color),
                const SizedBox(width: 4),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CheckCircle extends StatelessWidget {
  const _CheckCircle({required this.done, required this.color});

  final bool done;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutBack,
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: done ? color : Colors.transparent,
        border: Border.all(color: done ? color : context.colors.outlineVariant, width: 2),
      ),
      child: AnimatedScale(
        scale: done ? 1 : 0,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutBack,
        child: const Icon(Icons.check_rounded, size: 18, color: Colors.white),
      ),
    );
  }
}
