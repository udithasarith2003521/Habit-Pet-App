import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'core/constants.dart';
import 'services/update_service.dart';
import 'state/app_state.dart';
import 'ui/root_shell.dart';
import 'ui/screens/onboarding_screen.dart';
import 'ui/theme.dart';

class HabitPetApp extends StatefulWidget {
  const HabitPetApp({super.key});

  @override
  State<HabitPetApp> createState() => _HabitPetAppState();
}

class _HabitPetAppState extends State<HabitPetApp> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _onResume);
    // Check for in-app updates after the first frame so startup stays fast.
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<UpdateService>().init());
  }

  void _onResume() {
    context.read<AppState>().refreshDay();
    context.read<UpdateService>().checkForUpdates();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = context.select<AppState, ThemeMode>((s) => s.themeMode);
    final hasPet = context.select<AppState, bool>((s) => s.hasPet);

    return MaterialApp(
      title: appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      builder: (context, child) {
        final dark = Theme.of(context).brightness == Brightness.dark;
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: (dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark).copyWith(
            statusBarColor: Colors.transparent,
            systemNavigationBarColor: Colors.transparent,
          ),
          child: child!,
        );
      },
      home: AnimatedSwitcher(
        duration: const Duration(milliseconds: 450),
        child: hasPet
            ? const RootShell(key: ValueKey('shell'))
            : const OnboardingScreen(key: ValueKey('onboarding')),
      ),
    );
  }
}
