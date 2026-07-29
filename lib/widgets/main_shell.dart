import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../screens/home_screen.dart';
import '../screens/search_screen.dart';
import '../screens/tickets_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/group_sync_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../screens/login_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  final _screens = const [
    HomeScreen(),
    SearchScreen(),
    TicketsScreen(),
    GroupSyncScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppTheme.background,
        elevation: 0,
        leadingWidth: 200,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16.0),
          child: Row(
            children: [
              const CircleAvatar(
                radius: 16,
                backgroundColor: AppTheme.accentGreen,
                child: Icon(Icons.person, size: 18, color: Colors.white),
              ),
              const SizedBox(width: 8),
              const Text(
                'Traveller',
                style: TextStyle(color: AppTheme.softWhite, fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.exit_to_app, color: AppTheme.softWhite),
            onPressed: () async {
              final prefs = await SharedPreferences.getInstance();
              await prefs.remove('token');
              if (mounted) {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                );
              }
            },
          ),
        ],
      ),
      body: _screens[_currentIndex],
      bottomNavigationBar: NavigationBar(
        backgroundColor: AppTheme.background,
        indicatorColor: AppTheme.accentGreenLight,
        selectedIndex: _currentIndex,
        onDestinationSelected: (i) => setState(() => _currentIndex = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined, color: AppTheme.mutedText), selectedIcon: Icon(Icons.home, color: AppTheme.accentGreen), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.search_outlined, color: AppTheme.mutedText), selectedIcon: Icon(Icons.search, color: AppTheme.accentGreen), label: 'Search'),
          NavigationDestination(icon: Icon(Icons.confirmation_num_outlined, color: AppTheme.mutedText), selectedIcon: Icon(Icons.confirmation_num, color: AppTheme.accentGreen), label: 'Tickets'),
          NavigationDestination(icon: Icon(Icons.group_outlined, color: AppTheme.mutedText), selectedIcon: Icon(Icons.group, color: AppTheme.accentGreen), label: 'Group Sync'),
          NavigationDestination(icon: Icon(Icons.person_outline, color: AppTheme.mutedText), selectedIcon: Icon(Icons.person, color: AppTheme.accentGreen), label: 'Profile'),
        ],
      ),
    );
  }
}