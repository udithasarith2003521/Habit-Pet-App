import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../logic/pet_engine.dart';
import '../../models/habit.dart';
import '../../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/habit_editor_sheet.dart';
import '../widgets/heatmap.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  static const _weeks = 12;

  @override
  Widget build(BuildContext context) {
    final habits = context.select<AppState, List<Habit>>((s) => s.habits);
    final level = context.select<AppState, int>((s) => s.pet?.level ?? 1);
    final now = context.read<AppState>().now;

    final total = PetEngine.totalCompletions(habits);
    final rate = PetEngine.completionRate(habits, now);
    final best = habits.fold<int>(0, (m, h) {
      final b = PetEngine.bestStreak(h, now);
      return b > m ? b : m;
    });
    final cells = PetEngine.heatmap(habits, now, weeks: _weeks);

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            sliver: SliverList.list(
              children: [
                Text('Progress', style: context.textStyles.headlineMedium),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: _SummaryTile(
                        icon: Icons.military_tech_rounded,
                        color: AppColors.xp,
                        value: '$level',
                        label: 'Pet level',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _SummaryTile(
                        icon: Icons.task_alt_rounded,
                        color: context.colors.primary,
                        value: '${(rate * 100).round()}%',
                        label: '30-day rate',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _SummaryTile(
                        icon: Icons.local_fire_department_rounded,
                        color: AppColors.streak,
                        value: '$best',
                        label: 'Best streak',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(child: Text('Last $_weeks weeks', style: context.textStyles.titleMedium)),
                            Text(
                              plural(total, 'check-in'),
                              style: context.textStyles.labelMedium?.copyWith(color: context.mutedText),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Heatmap(cells: cells, weeks: _weeks),
                        const SizedBox(height: 12),
                        _Legend(color: context.colors.primary),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                const SectionTitle('Your habits'),
                const SizedBox(height: 12),
              ],
            ),
          ),
          if (habits.isEmpty)
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverToBoxAdapter(
                child: Text(
                  'Add habits on the Today tab to see stats here.',
                  style: context.textStyles.bodyMedium?.copyWith(color: context.mutedText),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverList.separated(
                itemCount: habits.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, i) => _HabitStatsCard(habit: habits[i], now: now),
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ),
    );
  }
}

class _SummaryTile extends StatelessWidget {
  const _SummaryTile({required this.icon, required this.color, required this.value, required this.label});

  final IconData icon;
  final Color color;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 10),
            Text(value, style: context.textStyles.headlineSmall),
            Text(label, style: context.textStyles.labelSmall?.copyWith(color: context.mutedText)),
          ],
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    Widget box(Color c) => Container(
          width: 10,
          height: 10,
          margin: const EdgeInsets.symmetric(horizontal: 2),
          decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(3)),
        );
    final style = context.textStyles.labelSmall?.copyWith(color: context.mutedText);
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text('Less', style: style),
        const SizedBox(width: 6),
        box(context.colors.onSurface.withValues(alpha: 0.07)),
        box(color.withValues(alpha: 0.35)),
        box(color.withValues(alpha: 0.65)),
        box(color),
        const SizedBox(width: 6),
        Text('More', style: style),
      ],
    );
  }
}

class _HabitStatsCard extends StatelessWidget {
  const _HabitStatsCard({required this.habit, required this.now});

  final Habit habit;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final color = AppColors.habit(habit.colorIndex);
    final current = PetEngine.currentStreak(habit, now);
    final best = PetEngine.bestStreak(habit, now);
    final rate = PetEngine.completionRate([habit], now);

    return Card(
      child: InkWell(
        onTap: () => showHabitEditor(context, habit: habit),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  IconBadge(icon: habit.icon.icon, color: color, size: 40),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(habit.name, style: context.textStyles.titleSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                        Text(
                          scheduleLabel(habit.weekdays),
                          style: context.textStyles.bodySmall?.copyWith(color: context.mutedText),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, color: context.mutedText),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  _Metric(label: 'Current', value: plural(current, 'day')),
                  _Metric(label: 'Best', value: plural(best, 'day')),
                  _Metric(label: '30 days', value: '${(rate * 100).round()}%'),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: context.textStyles.labelSmall?.copyWith(color: context.mutedText)),
          const SizedBox(height: 2),
          Text(value, style: context.textStyles.titleSmall),
        ],
      ),
    );
  }
}
