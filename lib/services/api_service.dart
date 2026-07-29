import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart' show TimeOfDay;
import 'api_config.dart';

class ApiService {
  static String get baseUrl => '${ApiConfig.baseUrl}/api';

  static Future<String?> _getToken() async {
    final p = await SharedPreferences.getInstance();
    return p.getString('token');
  }

  static Future<Map<String, String>> get _headers async {
    final token = await _getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null && token != 'demo_token') 'Authorization': 'Bearer $token',
    };
  }

  static Future<dynamic> _get(String path) async {
    final res = await http.get(Uri.parse('$baseUrl$path'), headers: await _headers).timeout(const Duration(seconds: 30));
    final data = jsonDecode(res.body);
    if (res.statusCode == 200) return data;
    throw Exception(data['message'] ?? 'Request failed');
  }

  static Future<dynamic> _post(String path, Map<String, dynamic> body) async {
    final res = await http.post(Uri.parse('$baseUrl$path'), headers: await _headers, body: jsonEncode(body)).timeout(const Duration(seconds: 30));
    final data = jsonDecode(res.body);
    if (res.statusCode >= 200 && res.statusCode < 300) return data;
    throw Exception(data['message'] ?? 'Request failed');
  }

  // ── Auth ────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> login(String email, String password) async =>
    await _post('/auth/login', {'email': email, 'password': password});

  static Future<Map<String, dynamic>> register(String name, String email, String password) async =>
    await _post('/auth/register', {'name': name, 'email': email, 'password': password});

  static Future<void> sendSignupOtp(String email, String password) async =>
    await _post('/auth/signup-otp', {'email': email, 'password': password});

  static Future<Map<String, dynamic>> verifySignupOtp(String email, String otp) async =>
    await _post('/auth/signup-verify', {'email': email, 'otp': otp});

  static Future<Map<String, dynamic>> getMe() async => await _get('/auth/me');

  static Future<void> sendOtp(String phone) async =>
    await _post('/auth/send-otp', {'phone': phone});

  static Future<Map<String, dynamic>> verifyOtp(String phone, String otp) async =>
    await _post('/auth/verify-otp', {'phone': phone, 'otp': otp});

  static Future<Map<String, dynamic>> forgotPassword(String email) async =>
    await _post('/auth/forgot-password', {'email': email});

  static Future<void> resetPassword(String email, String otp, String newPassword) async =>
    await _post('/auth/reset-password', {'email': email, 'otp': otp, 'new_password': newPassword});

  static Future<void> logout() async {
    try { await _post('/auth/logout', {}); } catch (_) {}
  }

  // ── Route search — accepts any location ─────────────────────
  static Future<Map<String, dynamic>> planJourney({
    required double fromLat,
    required double fromLng,
    required String fromName,
    required double toLat,
    required double toLng,
    required String toName,
    String? departureTime,
    bool ownVehicle = false,
    String priority = 'balanced',
    int passengers = 1,
    String luggage = 'cabin',
    String vibe = 'default',
  }) async {
    final now = TimeOfDay.now();
    final hh  = now.hour.toString().padLeft(2, '0');
    final mm  = now.minute.toString().padLeft(2, '0');

    final res = await http.post(
      Uri.parse('$baseUrl/journey/plan'),
      headers: await _headers,
      body: jsonEncode({
        'from': { 'lat': fromLat, 'lng': fromLng, 'name': fromName },
        'to':   { 'lat': toLat,   'lng': toLng,   'name': toName   },
        'departureTime': departureTime ?? '$hh:$mm',
        'preferences': {
          'ownVehicle': ownVehicle,
          'priority': priority,
          'passengers': passengers,
          'luggage': luggage,
          'vibe': vibe,
        }
      }),
    );

    if (res.statusCode == 200) {
      return jsonDecode(res.body);
    }
    throw Exception('Journey plan failed: ${res.body}');
  }

  // ── Group Trip Sync REST API ─────────────────────────────────
  static Future<Map<String, dynamic>> createGroupSession({
    required String name,
    required double lat,
    required double lng,
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/group/create'),
      headers: await _headers,
      body: jsonEncode({
        'destination': {
          'name': name,
          'lat': lat,
          'lng': lng,
        }
      }),
    );
    if (res.statusCode == 200) {
      return jsonDecode(res.body);
    }
    throw Exception('Failed to create group session: ${res.body}');
  }

  static Future<Map<String, dynamic>> getGroupSession(String code) async {
    final res = await http.get(
      Uri.parse('$baseUrl/group/$code'),
      headers: await _headers,
    );
    if (res.statusCode == 200) {
      return jsonDecode(res.body);
    }
    throw Exception('Failed to fetch group session: ${res.body}');
  }

  // ── Autocomplete — call on every keystroke ──────────────────
  static Future<List<dynamic>> autocomplete(String query) async {
    final data = await _get('/routes/autocomplete?q=${Uri.encodeComponent(query)}');
    return data['results'] ?? [];
  }

  // ── Reverse geocode — coords to address ─────────────────────
  static Future<Map<String, dynamic>?> reverseGeocode(double lat, double lng) async {
    try {
      return await _get('/routes/reverse?lat=$lat&lng=$lng');
    } catch (_) { return null; }
  }



  // ── Journey breakdown ────────────────────────────────────────
  static Future<Map<String, dynamic>> getJourneyBreakdown(String from, String to) async =>
    await _get('/routes/breakdown?from=${Uri.encodeComponent(from)}&to=${Uri.encodeComponent(to)}');

  // ── User profile & stats ─────────────────────────────────────
  static Future<Map<String, dynamic>> getProfile() async => await _get('/users/profile');

  static Future<void> updateProfile({
    required String name,
    required String phone,
    String? address,
  }) async {
    await _post('/users/profile', {
      'name': name,
      'phone': phone,
      if (address != null) 'address': address,
    });
  }

  // ── Search history ───────────────────────────────────────────
  static Future<List<dynamic>> getHistory() async {
    final data = await _get('/users/history');
    return data['history'] ?? [];
  }

  // ── Saved journeys ───────────────────────────────────────────
  static Future<List<dynamic>> getSavedJourneys() async {
    final data = await _get('/users/journeys');
    return data['journeys'] ?? [];
  }

  static Future<void> saveJourney(Map<String, dynamic> journey) async =>
    await _post('/users/journeys', journey);

  // ── Preferences ──────────────────────────────────────────────
  static Future<Map<String, dynamic>> getPreferences() async {
    final data = await _get('/users/preferences');
    return data['preferences'] ?? {};
  }

  static Future<void> savePreferences(Map<String, dynamic> prefs) async =>
    await _post('/users/preferences', {'preferences': prefs});

  // ── Bookings / Tickets ───────────────────────────────────────
  static Future<List<dynamic>> getBookings() async {
    final data = await _get('/users/bookings');
    return data['bookings'] ?? [];
  }

  static Future<Map<String, dynamic>> createBooking(Map<String, dynamic> booking) async =>
    await _post('/users/bookings', booking);

  static Future<Map<String, dynamic>> checkinBooking(String bookingId, String seatPreference) async =>
    await _post('/users/bookings/$bookingId/checkin', {'seatPreference': seatPreference});
}