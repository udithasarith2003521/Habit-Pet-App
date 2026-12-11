import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'data/storage.dart';
import 'services/update_service.dart';
import 'state/app_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  final results = await Future.wait([
    Storage.open(),
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]),
  ]);
  final appState = AppState(results.first as Storage)..load();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AppState>.value(value: appState),
        ChangeNotifierProvider<UpdateService>(create: (_) => UpdateService()),
      ],
      child: const HabitPetApp(),
    ),
  );
}
