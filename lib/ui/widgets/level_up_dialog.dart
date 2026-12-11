import 'package:material_ui/material_ui.dart';

import '../../models/pet.dart';
import '../theme.dart';
import 'pet_view.dart';

Future<void> showLevelUpDialog(BuildContext context, {required Pet pet, required bool evolved}) {
  return showDialog<void>(
    context: context,
    builder: (ctx) => Dialog(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            PetView(
              colorIndex: pet.colorIndex,
              stage: pet.stage,
              mood: PetMood.ecstatic,
              size: 160,
              interactive: false,
            ),
            const SizedBox(height: 12),
            Text(evolved ? 'Your pet evolved!' : 'Level up!', style: ctx.textStyles.headlineSmall),
            const SizedBox(height: 8),
            Text(
              evolved
                  ? '${pet.name} grew into a ${pet.stage.label} at level ${pet.level}.'
                  : '${pet.name} reached level ${pet.level}. Keep it up!',
              textAlign: TextAlign.center,
              style: ctx.textStyles.bodyMedium?.copyWith(color: ctx.mutedText),
            ),
            const SizedBox(height: 24),
            FilledButton(onPressed: () => Navigator.pop(ctx), child: const Text('Awesome')),
          ],
        ),
      ),
    ),
  );
}
