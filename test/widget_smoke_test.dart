import 'package:calcly/app.dart';
import 'package:calcly/data/database.dart';
import 'package:calcly/data/history_repository.dart';
import 'package:calcly/data/settings_repository.dart';
import 'package:calcly/state/calculator_controller.dart';
import 'package:calcly/state/history_controller.dart';
import 'package:calcly/state/settings_controller.dart';
import 'package:calcly/ui/widgets/calc_key.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Finder key(String label) => find.descendant(
      of: find.byType(CalcKey),
      matching: find.text(label),
    );

void main() {
  sqfliteFfiInit();

  Future<void> pumpApp(WidgetTester tester) async {
    final db = await tester.runAsync(() => AppDatabase.open(
        path: inMemoryDatabasePath, factory: databaseFactoryFfi));
    addTearDown(() => tester.runAsync(() => db!.close()));
    final history = HistoryController(HistoryRepository(db!));
    final settings = SettingsController(SettingsRepository(db));
    await tester.pumpWidget(MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: history),
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider(create: (_) => CalculatorController(history)),
      ],
      child: const CalclyApp(),
    ));
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String label) async {
    await tester.tap(key(label));
    await tester.pump(const Duration(milliseconds: 50));
  }

  testWidgets('2 + 2 = mostra 4 e a conta aparece no histórico',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await pumpApp(tester);

    await tap(tester, '2');
    await tap(tester, '+');
    await tap(tester, '2');
    await tap(tester, '=');
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pumpAndSettle();

    expect(find.text('4'), findsWidgets);
    expect(find.text('2 + 2 ='), findsOneWidget);

    await tester.tap(find.byTooltip('Histórico'));
    await tester.pumpAndSettle();

    expect(find.text('Histórico'), findsWidgets);
    expect(find.text('2 + 2'), findsOneWidget);
    expect(find.text('Suas contas aparecem aqui'), findsNothing);
  });

  testWidgets('histórico vazio mostra estado vazio', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await pumpApp(tester);

    await tester.tap(find.byTooltip('Histórico'));
    await tester.pumpAndSettle();
    expect(find.text('Suas contas aparecem aqui'), findsOneWidget);
  });

  testWidgets('divisão por zero mostra aviso sem travar', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await pumpApp(tester);

    await tap(tester, '5');
    await tap(tester, '÷');
    await tap(tester, '0');
    await tap(tester, '=');
    await tester.pumpAndSettle();
    expect(find.text('Não é possível dividir por zero'), findsOneWidget);
  });

  testWidgets('tablet/paisagem mostra histórico ao lado', (tester) async {
    await tester.binding.setSurfaceSize(const Size(900, 420));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await pumpApp(tester);
    expect(find.text('Suas contas aparecem aqui'), findsOneWidget);
    expect(find.byTooltip('Histórico'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('fonte grande (1.3x) e tela pequena não estouram o layout',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpApp(tester);
    for (final k in ['9', '9', '9', '9', '9', '9', '9', '9', '9', '9']) {
      await tap(tester, k);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('teclas com área de toque de pelo menos 48dp', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await pumpApp(tester);
    for (final e in tester.widgetList<CalcKey>(find.byType(CalcKey))) {
      final size = tester.getSize(find.byWidget(e));
      expect(size.width, greaterThanOrEqualTo(48));
      expect(size.height, greaterThanOrEqualTo(48));
    }
  });
}
