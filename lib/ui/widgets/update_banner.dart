import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../services/update_service.dart';
import '../theme.dart';

/// Shown on the home screen once a downloaded update is ready.
class UpdateBanner extends StatelessWidget {
  const UpdateBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final ready = context.select<UpdateService, bool>((u) => u.state == AppUpdateState.readyToRestart);
    return AnimatedSize(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
      child: ready ? const _Banner() : const SizedBox(width: double.infinity),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Material(
        color: colors.primary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
          child: Row(
            children: [
              Icon(Icons.system_update_rounded, color: colors.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Update ready', style: context.textStyles.titleSmall),
                    Text(
                      'Restart the app to get the latest version.',
                      style: context.textStyles.bodySmall?.copyWith(color: context.mutedText),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () => confirmRestart(context),
                child: const Text('Restart'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> confirmRestart(BuildContext context) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Apply update'),
      content: const Text('The app will close. Open it again to use the new version. Your data is safe.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Later')),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Close app'),
        ),
      ],
    ),
  );
  if (ok == true && context.mounted) {
    await context.read<UpdateService>().closeAppToApply();
  }
}
