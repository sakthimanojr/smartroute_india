import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

  /// Helper to shorten location names (e.g. "Chennai Central Railway Station, Kannappar Thidal, Chennai..." -> "Chennai Central")
  static String shortenName(String raw) {
    if (raw.trim().isEmpty) return raw;
    String clean = raw.trim();
    
    // Remove postal zip codes (e.g. 600003, 600017)
    clean = clean.replaceAll(RegExp(r'\b\d{5,6}\b'), '').trim();
    
    // Split by comma
    final parts = clean.split(',').map((p) => p.trim()).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return clean;
    
    String first = parts.first;
    
    // Common location cleanups for neat display
    first = first.replaceAll(RegExp(r'\s+Railway\s+Station', caseSensitive: false), ' Central');
    first = first.replaceAll(RegExp(r'\s+Bus\s+Terminus', caseSensitive: false), '');
    first = first.replaceAll(RegExp(r'\s+International\s+Airport', caseSensitive: false), ' Airport');
    
    if (first.length > 22) {
      return '${first.substring(0, 20)}...';
    }
    return first;
  }

  /// Save a recent search after a journey search
  static Future<void> saveRecentSearch({
    required String from,
    required String to,
    required List<String> modes,
    required int cost,
    required int durationMin,
  }) async {
    final shortFrom = shortenName(from);
    final shortTo = shortenName(to);

    try {
      final prefs = await SharedPreferences.getInstance();
      final String? raw = prefs.getString('recent_searches_list');
      List<dynamic> list = raw != null ? jsonDecode(raw) : [];

      // Remove duplicate if same from & to already exists
      list.removeWhere((item) =>
          item['from_name'] == shortFrom && item['to_name'] == shortTo);

      // Add to top of list
      list.insert(0, {
        'from_name': shortFrom,
        'to_name': shortTo,
        'full_from': from,
        'full_to': to,
        'modes': modes.join(','),
        'cost': cost,
        'duration_min': durationMin,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      });

      // Keep maximum 10 recent searches
      if (list.length > 10) {
        list = list.sublist(0, 10);
      }

      await prefs.setString('recent_searches_list', jsonEncode(list));
    } catch (e) {
      // Fallback
    }

    // Also attempt storing in SQLite if available
    try {
      final db = await database;
      await db.insert(
        'recent_searches',
        {
          'from_name': shortFrom,
          'to_name': shortTo,
          'modes': modes.join(','),
          'cost': cost,
          'duration_min': durationMin,
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (_) {}
  }

  /// Fetch recent searches, newest first
  static Future<List<Map<String, dynamic>>> getRecentSearches({int limit = 5}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? raw = prefs.getString('recent_searches_list');
      if (raw != null) {
        final List<dynamic> list = jsonDecode(raw);
        final results = list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
        if (results.isNotEmpty) {
          return results.take(limit).toList();
        }
      }
    } catch (_) {}

    try {
      final db = await database;
      return await db.query(
        'recent_searches',
        orderBy: 'timestamp DESC',
        limit: limit,
      );
    } catch (_) {
      return [];
    }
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
