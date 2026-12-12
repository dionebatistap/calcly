import 'package:calcly/data/database.dart';
import 'package:calcly/data/history_repository.dart';
import 'package:calcly/data/settings_repository.dart';
import 'package:calcly/models/history_entry.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

HistoryEntry entry(int n) => HistoryEntry(
      expression: '$n + 1',
      result: '${n + 1}',
      createdAt: DateTime.fromMillisecondsSinceEpoch(1000 + n),
    );

void main() {
  sqfliteFfiInit();

  late Database db;
  late HistoryRepository repo;
  late SettingsRepository settings;

  setUp(() async {
    db = await AppDatabase.open(
        path: inMemoryDatabasePath, factory: databaseFactoryFfi);
    repo = HistoryRepository(db, maxEntries: 5);
    settings = SettingsRepository(db);
  });

  tearDown(() => db.close());

  test('insere e lista, mais recentes primeiro', () async {
    await repo.insert(entry(1));
    await repo.insert(entry(2));
    final list = await repo.list();
    expect(list.map((e) => e.expression), ['2 + 1', '1 + 1']);
    expect(list.first.id, isNotNull);
    expect(list.first.createdAt.millisecondsSinceEpoch, 1002);
  });

  test('insert devolve a entrada com id', () async {
    final saved = await repo.insert(entry(1));
    expect(saved.id, isNotNull);
  });

  test('apaga uma entrada', () async {
    final a = await repo.insert(entry(1));
    await repo.insert(entry(2));
    await repo.delete(a.id!);
    expect((await repo.list()).single.expression, '2 + 1');
  });

  test('desfazer: reinserir mantém a data original', () async {
    final a = await repo.insert(entry(1));
    await repo.insert(entry(2));
    await repo.delete(a.id!);
    await repo.insert(a);
    final list = await repo.list();
    expect(list.map((e) => e.expression), ['2 + 1', '1 + 1']);
  });

  test('limpa tudo', () async {
    await repo.insert(entry(1));
    await repo.insert(entry(2));
    await repo.clear();
    expect(await repo.list(), isEmpty);
    expect(await repo.count(), 0);
  });

  test('mantém só o limite, apagando os mais antigos', () async {
    for (var i = 0; i < 8; i++) {
      await repo.insert(entry(i));
    }
    final list = await repo.list();
    expect(list, hasLength(5));
    expect(list.first.expression, '7 + 1');
    expect(list.last.expression, '3 + 1');
  });

  test('histórico vazio não quebra', () async {
    expect(await repo.list(), isEmpty);
    await repo.clear();
  });

  test('configurações: ler, gravar e sobrescrever', () async {
    expect(await settings.get('theme'), isNull);
    await settings.set('theme', 'dark');
    expect(await settings.get('theme'), 'dark');
    await settings.set('theme', 'light');
    expect(await settings.get('theme'), 'light');
  });
}
