import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DbService {
  static Database? _database;

  static Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await initDB();
    return _database!;
  }

  static Future<Database> initDB() async {
    String path = join(await getDatabasesPath(), 'smartroute.db');
    return await openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE route_cache(
            id TEXT PRIMARY KEY,
            from_name TEXT,
            to_name TEXT,
            response_json TEXT,
            timestamp INTEGER
          )
        ''');
        await db.execute('''
          CREATE TABLE recent_searches(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            from_name TEXT,
            to_name TEXT,
            modes TEXT,
            cost INTEGER,
            duration_min INTEGER,
            timestamp INTEGER
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('''
            CREATE TABLE IF NOT EXISTS recent_searches(
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              from_name TEXT,
              to_name TEXT,
              modes TEXT,
              cost INTEGER,
              duration_min INTEGER,
              timestamp INTEGER
            )
          ''');
        }
      },
    );
  }

  /// Save a recent search after a successful journey search
  static Future<void> saveRecentSearch({
    required String from,
    required String to,
    required List<String> modes,
    required int cost,
    required int durationMin,
  }) async {
    final db = await database;
    await db.insert(
      'recent_searches',
      {
        'from_name': from,
        'to_name': to,
        'modes': modes.join(','),
        'cost': cost,
        'duration_min': durationMin,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    // Keep only the last 10 searches
    final rows = await db.query('recent_searches', orderBy: 'timestamp DESC');
    if (rows.length > 10) {
      final oldest = rows.last['id'];
      await db.delete('recent_searches', where: 'id = ?', whereArgs: [oldest]);
    }
  }

  /// Fetch recent searches, newest first
  static Future<List<Map<String, dynamic>>> getRecentSearches({int limit = 5}) async {
    final db = await database;
    return await db.query(
      'recent_searches',
      orderBy: 'timestamp DESC',
      limit: limit,
    );
  }

  static Future<void> cacheRouteSearch(
      String from, String to, Map<String, dynamic> response) async {
    final db = await database;
    final id = '${from.toLowerCase()}_${to.toLowerCase()}';
    await db.insert(
      'route_cache',
      {
        'id': id,
        'from_name': from,
        'to_name': to,
        'response_json': jsonEncode(response),
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<Map<String, dynamic>?> getCachedRouteSearch(
      String from, String to) async {
    final db = await database;
    final id = '${from.toLowerCase()}_${to.toLowerCase()}';
    final List<Map<String, dynamic>> maps = await db.query(
      'route_cache',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      // Check if cache is older than 1 hour
      final timestamp = maps.first['timestamp'] as int;
      if (DateTime.now().millisecondsSinceEpoch - timestamp > 3600000) {
        return null; // Expired
      }
      return jsonDecode(maps.first['response_json'] as String);
    }
    return null;
  }
}
