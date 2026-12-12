import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Abertura e migração do SQLite. Só os repositórios usam o [Database].
class AppDatabase {
  static const int version = 1;
  static const String fileName = 'calcly.db';

  /// Abre o banco. Em testes, passe [path] (`inMemoryDatabasePath`) e
  /// uma [factory] (`databaseFactoryFfi`).
  static Future<Database> open({String? path, DatabaseFactory? factory}) async {
    final f = factory ?? databaseFactory;
    final dbPath = path ?? p.join(await f.getDatabasesPath(), fileName);
    return f.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(
        version: version,
        onCreate: _onCreate,
        onUpgrade: _onUpgrade,
      ),
    );
  }

  static Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE history (
        id          INTEGER PRIMARY KEY AUTOINCREMENT,
        expression  TEXT    NOT NULL,
        result      TEXT    NOT NULL,
        created_at  INTEGER NOT NULL
      )''');
    await db.execute(
      'CREATE INDEX idx_history_created ON history(created_at DESC)',
    );
    await db.execute('''
      CREATE TABLE settings (
        key   TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )''');
  }

  static Future<void> _onUpgrade(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    // Migrações futuras entram aqui, uma por versão:
    // if (oldVersion < 2) { ... }
  }
}
