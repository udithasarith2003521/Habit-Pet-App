import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../services/update_service.dart';
import '../../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/update_banner.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          Text('Settings', style: context.textStyles.headlineMedium),
          const SizedBox(height: 24),
          const SettingsGroup(title: 'Your pet', children: [_PetNameTile()]),
          const SizedBox(height: 24),
          const SettingsGroup(title: 'Appearance', children: [_ThemeTile()]),
          const SizedBox(height: 24),
          const SettingsGroup(title: 'App updates', children: [_UpdateTile()]),
          const SizedBox(height: 24),
          SettingsGroup(
            title: 'Data',
            children: [
              ListTile(
                leading: const Icon(Icons.restart_alt_rounded, color: AppColors.danger),
                title: const Text('Reset everything', style: TextStyle(color: AppColors.danger)),
                subtitle: const Text('Delete your pet, habits and history'),
                onTap: () => _confirmReset(context),
              ),
            ],
          ),
          const SizedBox(height: 32),
          Center(
            child: Text(
              '$appName v$appVersion',
              style: context.textStyles.labelMedium?.copyWith(color: context.mutedText),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmReset(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset everything?'),
        content: const Text('Your pet, habits and all history will be permanently deleted. This cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) await context.read<AppState>().resetAll();
  }
}

class _PetNameTile extends StatelessWidget {
  const _PetNameTile();

  @override
  Widget build(BuildContext context) {
    final name = context.select<AppState, String>((s) => s.pet?.name ?? '');
    return ListTile(
      leading: Icon(Icons.pets_rounded, color: context.colors.primary),
      title: const Text('Name'),
      subtitle: Text(name),
      trailing: const Icon(Icons.edit_outlined, size: 20),
      onTap: () async {
        final controller = TextEditingController(text: name);
        final result = await showDialog<String>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Rename your pet'),
            content: TextField(
              controller: controller,
              autofocus: true,
              maxLength: 20,
              textCapitalization: TextCapitalization.words,
              onSubmitted: (v) => Navigator.pop(ctx, v),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
              TextButton(onPressed: () => Navigator.pop(ctx, controller.text), child: const Text('Save')),
            ],
          ),
        );
        controller.dispose();
        if (result != null && context.mounted) context.read<AppState>().renamePet(result);
      },
    );
  }
}

class _ThemeTile extends StatelessWidget {
  const _ThemeTile();

  @override
  Widget build(BuildContext context) {
    final mode = context.select<AppState, ThemeMode>((s) => s.themeMode);
    return Padding(
      padding: const EdgeInsets.all(16),
      child: SizedBox(
        width: double.infinity,
        child: SegmentedButton<ThemeMode>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(value: ThemeMode.system, label: Text('System'), icon: Icon(Icons.brightness_auto_rounded)),
            ButtonSegment(value: ThemeMode.light, label: Text('Light'), icon: Icon(Icons.light_mode_rounded)),
            ButtonSegment(value: ThemeMode.dark, label: Text('Dark'), icon: Icon(Icons.dark_mode_rounded)),
          ],
          selected: {mode},
          onSelectionChanged: (s) => context.read<AppState>().setThemeMode(s.first),
        ),
      ),
    );
  }
}

class _UpdateTile extends StatelessWidget {
  const _UpdateTile();

  @override
  Widget build(BuildContext context) {
    final updates = context.watch<UpdateService>();
    final patch = updates.currentPatch;

    final (IconData icon, String title, String subtitle) = switch (updates.state) {
      AppUpdateState.unsupported => (
          Icons.info_outline_rounded,
          'Updates unavailable',
          'In-app updates work in release builds made with Shorebird.',
        ),
      AppUpdateState.checking => (Icons.sync_rounded, 'Checking for updates…', 'This only takes a moment.'),
      AppUpdateState.downloading => (Icons.downloading_rounded, 'Downloading update…', 'You can keep using the app.'),
      AppUpdateState.readyToRestart => (
          Icons.system_update_rounded,
          'Update ready',
          'Restart the app to apply it.',
        ),
      AppUpdateState.failed => (Icons.error_outline_rounded, 'Update check failed', 'Check your internet connection.'),
      AppUpdateState.upToDate => (Icons.verified_rounded, 'You are up to date', 'Latest version installed.'),
      AppUpdateState.idle => (Icons.system_update_alt_rounded, 'App updates', 'Check for the latest version.'),
    };
    final busy = updates.state == AppUpdateState.checking || updates.state == AppUpdateState.downloading;

    return Column(
      children: [
        ListTile(
          leading: busy
              ? const SizedBox.square(dimension: 24, child: CircularProgressIndicator(strokeWidth: 2.5))
              : Icon(icon, color: context.colors.primary),
          title: Text(title),
          subtitle: Text(patch == null ? subtitle : '$subtitle\nInstalled patch #$patch'),
          isThreeLine: patch != null,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: SizedBox(
            width: double.infinity,
            child: updates.state == AppUpdateState.readyToRestart
                ? FilledButton.icon(
                    style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                    onPressed: () => confirmRestart(context),
                    icon: const Icon(Icons.restart_alt_rounded),
                    label: const Text('Restart to update'),
                  )
                : OutlinedButton.icon(
                    onPressed: busy || !updates.isSupported ? null : () => updates.checkForUpdates(force: true),
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('Check for updates'),
                  ),
          ),
        ),
      ],
    );
  }
}
