import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

class ApiConfig {
  static const String baseUrl = kDebugMode
      ? (kIsWeb ? 'http://localhost:3000' : 'http://10.0.2.2:3000')
      : 'https://smart-route-india-2.onrender.com';

  /// Silently wakes up the Render backend on app start.
  /// Render free tier spins down after 15 min idle — this ping
  /// starts the wake-up early so users don't feel the cold start delay.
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
