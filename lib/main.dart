import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/login_screen.dart';
import 'widgets/main_shell.dart';
import 'theme/app_theme.dart';
import 'services/api_config.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Fire-and-forget: wake up Render backend in background
  // while the app continues loading — no delay to the user
  ApiConfig.ping();

  final prefs = await SharedPreferences.getInstance();
  final token = prefs.getString('token');
  runApp(SmartRouteApp(isLoggedIn: token != null));
}

class SmartRouteApp extends StatelessWidget {
  final bool isLoggedIn;
  const SmartRouteApp({super.key, required this.isLoggedIn});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SmartRoute India',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: isLoggedIn ? const MainShell() : const LoginScreen(),
    );
  }
}