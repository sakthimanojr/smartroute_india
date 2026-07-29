import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

class ApiConfig {
  static String _resolvedUrl = 'https://smart-route-india-2.onrender.com';

  static String get baseUrl => _resolvedUrl;

  /// Detects the backend server at startup.
  /// If running locally in debug mode, it pings the local server first.
  /// If the local server is reachable, it uses it. Otherwise, it falls back to the Render server.
  static Future<void> initialize() async {
    if (!kDebugMode) {
      _resolvedUrl = 'https://smart-route-india-2.onrender.com';
      // Wake up the production Render backend in the background
      ping();
      return;
    }

    const localUrl = kIsWeb ? 'http://localhost:3000' : 'http://10.0.2.2:3000';
    debugPrint('🔍 Debug mode: checking local server availability at $localUrl/api/health...');
    
    try {
      final response = await http.get(Uri.parse('$localUrl/api/health')).timeout(
        const Duration(milliseconds: 1000),
      );
      if (response.statusCode == 200) {
        _resolvedUrl = localUrl;
        debugPrint('✅ Local backend server is running and reachable. Connecting to local server: $_resolvedUrl');
      } else {
        _resolvedUrl = 'https://smart-route-india-2.onrender.com';
        debugPrint('⚠️ Local server check returned status ${response.statusCode}. Falling back to Render: $_resolvedUrl');
        ping();
      }
    } catch (e) {
      _resolvedUrl = 'https://smart-route-india-2.onrender.com';
      debugPrint('⚠️ Local backend server is unreachable ($e). Falling back to Render: $_resolvedUrl');
      ping();
    }
  }

  /// Silently wakes up the Render backend.
  static Future<void> ping() async {
    try {
      await http.get(Uri.parse('$baseUrl/api/health')).timeout(
        const Duration(seconds: 60),
      );
      debugPrint('✅ Backend is awake');
    } catch (e) {
      debugPrint('⚠️ Backend ping failed: $e');
    }
  }
}
