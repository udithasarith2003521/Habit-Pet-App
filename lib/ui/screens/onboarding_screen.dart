import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/habit.dart';
import '../../models/pet.dart';
import '../../state/app_state.dart';
import '../theme.dart';
import '../widgets/pet_view.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const List<StarterHabit> _starters = [
    (name: 'Drink 8 glasses of water', icon: HabitIcon.water, colorIndex: 4),
    (name: 'Read for 10 minutes', icon: HabitIcon.read, colorIndex: 0),
    (name: 'Take a 20 minute walk', icon: HabitIcon.walk, colorIndex: 6),
    (name: 'Meditate for 5 minutes', icon: HabitIcon.meditate, colorIndex: 1),
    (name: 'Sleep before 11 pm', icon: HabitIcon.sleep, colorIndex: 5),
  ];

  final _name = TextEditingController();
  int _color = 0;
  final Set<int> _picked = {0, 1};
  bool _saving = false;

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

  Future<void> _hatch() async {
    if (_name.text.trim().isEmpty || _saving) return;
    setState(() => _saving = true);
    await context.read<AppState>().createPet(
          name: _name.text,
          colorIndex: _color,
          starters: [for (final i in _picked) _starters[i]],
        );
  }

  @override
  Widget build(BuildContext context) {
    final text = context.textStyles;
    final petColor = AppColors.pet(_color);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
          children: [
            Center(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 400),
                width: 230,
                height: 230,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [petColor.withValues(alpha: 0.28), petColor.withValues(alpha: 0.0)],
                  ),
                ),
                alignment: Alignment.center,
                child: PetView(colorIndex: _color, stage: PetStage.baby, mood: PetMood.happy, size: 190),
              ),
            ),
            const SizedBox(height: 8),
            Text('Meet your new companion', textAlign: TextAlign.center, style: text.headlineMedium),
            const SizedBox(height: 10),
            Text(
              'Finish your daily habits to keep your pet happy and healthy. '
              'The more consistent you are, the more it grows.',
              textAlign: TextAlign.center,
              style: text.bodyLarge?.copyWith(color: context.mutedText, height: 1.4),
            ),
            const SizedBox(height: 32),
            TextField(
              controller: _name,
              maxLength: 20,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.done,
              decoration: const InputDecoration(
                hintText: 'Give your pet a name',
                prefixIcon: Icon(Icons.pets_rounded),
                counterText: '',
              ),
            ),
            const SizedBox(height: 20),
            Text('Colour', style: text.titleSmall?.copyWith(color: context.mutedText)),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (var i = 0; i < AppColors.petColors.length; i++)
                  Semantics(
                    label: AppColors.petColorNames[i],
                    selected: i == _color,
                    button: true,
                    child: GestureDetector(
                      onTap: () => setState(() => _color = i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: AppColors.pet(i),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: i == _color ? context.colors.onSurface : Colors.transparent,
                            width: 3,
                          ),
                        ),
                        child: i == _color ? const Icon(Icons.check_rounded, color: Colors.white) : null,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 28),
            Text('Pick a few habits to start', style: text.titleSmall?.copyWith(color: context.mutedText)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var i = 0; i < _starters.length; i++)
                  FilterChip(
                    avatar: Icon(_starters[i].icon.icon, size: 18, color: AppColors.habit(_starters[i].colorIndex)),
                    label: Text(_starters[i].name),
                    selected: _picked.contains(i),
                    showCheckmark: false,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    onSelected: (v) => setState(() => v ? _picked.add(i) : _picked.remove(i)),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'You can add or change habits any time.',
              style: text.bodySmall?.copyWith(color: context.mutedText),
            ),
            const SizedBox(height: 32),
            FilledButton(
              onPressed: _name.text.trim().isEmpty || _saving ? null : _hatch,
              child: const Text('Hatch my pet'),
            ),
          ],
        ),
      ),
    );
  }
}
