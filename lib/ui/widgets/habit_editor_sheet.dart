import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../models/habit.dart';
import '../../state/app_state.dart';
import '../theme.dart';

Future<void> showHabitEditor(BuildContext context, {Habit? habit}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => HabitEditorSheet(habit: habit),
  );
}

class HabitEditorSheet extends StatefulWidget {
  const HabitEditorSheet({super.key, this.habit});

  final Habit? habit;

  @override
  State<HabitEditorSheet> createState() => _HabitEditorSheetState();
}

class _HabitEditorSheetState extends State<HabitEditorSheet> {
  late final TextEditingController _name = TextEditingController(text: widget.habit?.name ?? '');
  late HabitIcon _icon = widget.habit?.icon ?? HabitIcon.water;
  late int _color = widget.habit?.colorIndex ?? 0;
  late final Set<int> _days = {...(widget.habit?.weekdays ?? Habit.everyDay)};

  bool get _isEditing => widget.habit != null;
  bool get _canSave => _name.text.trim().isNotEmpty && _days.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _name.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    final state = context.read<AppState>();
    final existing = widget.habit;
    if (existing == null) {
      state.addHabit(name: _name.text, icon: _icon, colorIndex: _color, weekdays: _days);
    } else {
      state.updateHabit(existing.copyWith(
        name: _name.text.trim(),
        icon: _icon,
        colorIndex: _color,
        weekdays: _days,
      ));
    }
    Navigator.pop(context);
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete habit?'),
        content: Text('"${widget.habit!.name}" and its history will be removed.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      context.read<AppState>().deleteHabit(widget.habit!.id);
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = context.textStyles;
    final accent = AppColors.habit(_color);

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_isEditing ? 'Edit habit' : 'New habit', style: text.headlineSmall),
            const SizedBox(height: 20),
            TextField(
              controller: _name,
              autofocus: !_isEditing,
              maxLength: 40,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              decoration: const InputDecoration(hintText: 'e.g. Drink 8 glasses of water', counterText: ''),
              onSubmitted: (_) => _canSave ? _save() : null,
            ),
            const SizedBox(height: 24),
            const _Label('Icon'),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final icon in HabitIcon.values)
                  _Selectable(
                    selected: icon == _icon,
                    color: accent,
                    tooltip: icon.label,
                    onTap: () => setState(() => _icon = icon),
                    child: Icon(icon.icon, size: 22, color: icon == _icon ? Colors.white : accent),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            const _Label('Color'),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (var i = 0; i < AppColors.habitColors.length; i++)
                  GestureDetector(
                    onTap: () => setState(() => _color = i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: AppColors.habit(i),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: i == _color ? context.colors.onSurface : Colors.transparent,
                          width: 2.5,
                        ),
                      ),
                      child: i == _color ? const Icon(Icons.check_rounded, color: Colors.white, size: 20) : null,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            _Label('Repeat · ${_days.isEmpty ? 'pick at least one day' : scheduleLabel(_days)}'),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (var d = 1; d <= 7; d++)
                  _Selectable(
                    selected: _days.contains(d),
                    color: accent,
                    circle: true,
                    tooltip: weekdayShort[d - 1],
                    onTap: () => setState(() => _days.contains(d) ? _days.remove(d) : _days.add(d)),
                    child: Text(
                      weekdayLetter[d - 1],
                      style: text.labelLarge?.copyWith(color: _days.contains(d) ? Colors.white : accent),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 28),
            FilledButton(
              onPressed: _canSave ? _save : null,
              child: Text(_isEditing ? 'Save changes' : 'Add habit'),
            ),
            if (_isEditing) ...[
              const SizedBox(height: 8),
              Center(
                child: TextButton.icon(
                  onPressed: _delete,
                  style: TextButton.styleFrom(foregroundColor: AppColors.danger),
                  icon: const Icon(Icons.delete_outline_rounded),
                  label: const Text('Delete habit'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Text(text, style: context.textStyles.titleSmall?.copyWith(color: context.mutedText)),
      );
}

class _Selectable extends StatelessWidget {
  const _Selectable({
    required this.selected,
    required this.color,
    required this.onTap,
    required this.child,
    required this.tooltip,
    this.circle = false,
  });

  final bool selected;
  final Color color;
  final VoidCallback onTap;
  final Widget child;
  final String tooltip;
  final bool circle;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Semantics(
        selected: selected,
        button: true,
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 42,
            height: 42,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected ? color : color.withValues(alpha: context.isDark ? 0.18 : 0.1),
              borderRadius: BorderRadius.circular(circle ? 21 : 13),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
