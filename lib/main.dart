import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'data/database.dart';
import 'data/history_repository.dart';
import 'data/settings_repository.dart';
import 'state/calculator_controller.dart';
import 'state/history_controller.dart';
import 'state/settings_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  final db = await AppDatabase.open();
  final history = HistoryController(HistoryRepository(db));
  final settings = SettingsController(SettingsRepository(db));
  await Future.wait([history.load(), settings.load()]);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: history),
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider(create: (_) => CalculatorController(history)),
      ],
      child: const CalclyApp(),
    ),
  );
}
