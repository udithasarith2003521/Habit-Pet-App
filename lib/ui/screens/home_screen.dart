import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../logic/pet_engine.dart';
import '../../models/habit.dart';
import '../../models/pet.dart';
import '../../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/habit_editor_sheet.dart';
import '../widgets/habit_tile.dart';
import '../widgets/level_up_dialog.dart';
import '../widgets/pet_view.dart';
import '../widgets/update_banner.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showHabitEditor(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New habit'),
      ),
      body: const SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: EdgeInsets.fromLTRB(20, 16, 20, 0),
              sliver: SliverList(
                delegate: SliverChildListDelegate.fixed([
                  _Header(),
                  SizedBox(height: 20),
                  UpdateBanner(),
                  _PetCard(),
                  SizedBox(height: 28),
                  _TodayHeader(),
                  SizedBox(height: 12),
                ]),
              ),
            ),
            _HabitList(),
            SliverToBoxAdapter(child: SizedBox(height: 110)),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    context.select<AppState, String>((s) => s.todayKey); // rebuild on new day
    final now = context.read<AppState>().now;
    final name = context.select<AppState, String>((s) => s.pet?.name ?? '');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          formatLongDate(now).toUpperCase(),
          style: context.textStyles.labelMedium?.copyWith(
            color: context.mutedText,
            letterSpacing: 1.0,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(greetingFor(now), style: context.textStyles.headlineMedium),
        Text(
          '$name is waiting for you',
          style: context.textStyles.bodyMedium?.copyWith(color: context.mutedText),
        ),
      ],
    );
  }
}

class _PetCard extends StatelessWidget {
  const _PetCard();

  @override
  Widget build(BuildContext context) {
    final pet = context.select<AppState, Pet?>((s) => s.pet);
    final mood = context.select<AppState, PetMood>((s) => s.mood);
    if (pet == null) return const SizedBox.shrink();
    final color = AppColors.pet(pet.colorIndex);
    final text = context.textStyles;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            color.withValues(alpha: context.isDark ? 0.30 : 0.22),
            color.withValues(alpha: context.isDark ? 0.10 : 0.06),
          ],
        ),
        border: Border.all(color: color.withValues(alpha: 0.18)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(pet.name, style: text.titleLarge, maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
              _Chip(label: '${pet.stage.label} · Lv ${pet.level}', color: color),
            ],
          ),
          PetView(colorIndex: pet.colorIndex, stage: pet.stage, mood: mood, size: 200),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: Column(
              key: ValueKey(mood),
              children: [
                Text(mood.title, style: text.titleMedium),
                const SizedBox(height: 2),
                Text(
                  mood.message,
                  textAlign: TextAlign.center,
                  style: text.bodySmall?.copyWith(color: context.mutedText),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: StatMeter(
                  icon: Icons.favorite_rounded,
                  label: 'Health',
                  value: '${pet.health}%',
                  progress: pet.health / Pet.maxHealth,
                  color: AppColors.health,
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: StatMeter(
                  icon: Icons.bolt_rounded,
                  label: 'XP',
                  value: '${pet.xpIntoLevel}/${pet.xpNeededForNext}',
                  progress: pet.levelProgress,
                  color: AppColors.xp,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: context.cardColor.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: context.textStyles.labelMedium?.copyWith(fontWeight: FontWeight.w700, color: context.colors.onSurface),
      ),
    );
  }
}

class _TodayHeader extends StatelessWidget {
  const _TodayHeader();

  @override
  Widget build(BuildContext context) {
    final total = context.select<AppState, int>((s) => s.todayHabits.length);
    final done = context.select<AppState, int>((s) => s.doneToday);
    return SectionTitle(
      "Today's habits",
      trailing: total == 0
          ? null
          : Row(
              children: [
                Text(
                  '$done of $total',
                  style: context.textStyles.labelLarge?.copyWith(color: context.mutedText),
                ),
                const SizedBox(width: 10),
                SizedBox.square(
                  dimension: 22,
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(end: done / total),
                    duration: const Duration(milliseconds: 500),
                    builder: (context, v, _) => CircularProgressIndicator(
                      value: v,
                      strokeWidth: 3.5,
                      strokeCap: StrokeCap.round,
                      backgroundColor: context.colors.primary.withValues(alpha: 0.15),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _HabitList extends StatelessWidget {
  const _HabitList();

  void _toggle(BuildContext context, Habit habit) {
    final state = context.read<AppState>();
    final result = state.toggleToday(habit.id);
    if (result != null && state.pet != null) {
      showLevelUpDialog(context, pet: state.pet!, evolved: result.evolved);
    }
  }

  @override
  Widget build(BuildContext context) {
    final today = context.select<AppState, List<Habit>>((s) => s.todayHabits);
    final hasAny = context.select<AppState, bool>((s) => s.habits.isNotEmpty);
    final now = context.read<AppState>().now;

    if (today.isEmpty) {
      return SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        sliver: SliverToBoxAdapter(child: _EmptyState(restDay: hasAny)),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      sliver: SliverList.separated(
        itemCount: today.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, i) {
          final habit = today[i];
          return HabitTile(
            key: ValueKey(habit.id),
            habit: habit,
            done: habit.isDoneOn(now),
            streak: PetEngine.currentStreak(habit, now),
            onToggle: () => _toggle(context, habit),
            onEdit: () => showHabitEditor(context, habit: habit),
          );
        },
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.restDay});

  final bool restDay;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          children: [
            Icon(
              restDay ? Icons.beach_access_rounded : Icons.add_task_rounded,
              size: 40,
              color: context.colors.primary,
            ),
            const SizedBox(height: 12),
            Text(restDay ? 'Rest day' : 'No habits yet', style: context.textStyles.titleMedium),
            const SizedBox(height: 4),
            Text(
              restDay
                  ? 'Nothing is scheduled for today. Enjoy it!'
                  : 'Add your first habit to start caring for your pet.',
              textAlign: TextAlign.center,
              style: context.textStyles.bodyMedium?.copyWith(color: context.mutedText),
            ),
          ],
        ),
      ),
    );
  }
}
