import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';
import 'bookings_screen.dart';
import 'edit_profile_screen.dart' as edit;
import 'otp_screen.dart' as otp;
import 'login_screen.dart' deferred as login_lib;
 
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
 
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}
 
class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic> _user = {};
  bool _loading      = true;
  bool _phoneVerified = false;
 
  @override
  void initState() {
    super.initState();
    _load();
  }
 
  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() => _phoneVerified = prefs.getBool('phone_verified') ?? false);
    try {
      final data = await ApiService.getProfile();
      setState(() { _user = data['user'] ?? {}; _loading = false; });
    } catch (_) {
      setState(() {
        _user = {
          'name':           prefs.getString('userName')  ?? 'User',
          'email':          prefs.getString('userEmail') ?? '',
          'phone':          prefs.getString('userPhone') ?? '',
          'total_trips':    0,
          'loyalty_points': 0,
          'total_money_saved': 0,
        };
        _loading = false;
      });
    }
  }
 
  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surface,
        title: const Text('Logout', style: TextStyle(color: AppTheme.softWhite)),
        content: const Text('Are you sure you want to logout?', style: TextStyle(color: AppTheme.mutedText)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel', style: TextStyle(color: AppTheme.softWhite))),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Logout', style: TextStyle(color: AppTheme.secondaryCyan))),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await ApiService.logout(); // ← Invalidate JWT on backend
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (mounted) {
      await login_lib.loadLibrary();
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => login_lib.LoginScreen()),
        (_) => false,
      );
    }
  }
 
  void _verifyPhone() {
    final phone = _user['phone'] ?? '';
    if (phone.isEmpty) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const edit.EditProfileScreen()))
        .then((_) => _load());
      return;
    }
    Navigator.push(context, MaterialPageRoute(
      builder: (_) => otp.OtpScreen(phone: phone, isFirstTime: false),
    )).then((verified) {
      if (verified == true) { setState(() => _phoneVerified = true); _load(); }
    });
  }
 
  @override
  Widget build(BuildContext context) {
    final name  = _user['name']  ?? 'User';
    final email = _user['email'] ?? '';
    final phone = _user['phone'] ?? '';
 
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator(color: AppTheme.accentGreen))
            : SingleChildScrollView(
                child: Column(children: [

 
                  // Profile header
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                    child: Column(children: [
                      Container(
                        width: 80, height: 80,
                        decoration: BoxDecoration(color: AppTheme.accentGreenLight, shape: BoxShape.circle),
                        child: Center(child: Text(name.isNotEmpty ? name[0].toUpperCase() : 'U',
                            style: const TextStyle(color: AppTheme.accentGreen, fontSize: 32, fontWeight: FontWeight.bold))),
                      ),
                      const SizedBox(height: 12),
                      Text(name, style: const TextStyle(color: AppTheme.softWhite, fontSize: 20, fontWeight: FontWeight.bold)),
                      if (email.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(email, style: const TextStyle(color: AppTheme.mutedText, fontSize: 13)),
                      ],
                      if (phone.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Row(mainAxisSize: MainAxisSize.min, children: [
                          Text(phone, style: const TextStyle(color: AppTheme.mutedText, fontSize: 13)),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: _phoneVerified ? AppTheme.accentGreen.withValues(alpha: 0.15) : Color(0xFFFFB800).withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(50),
                            ),
                            child: Text(
                              _phoneVerified ? 'Verified' : 'Unverified',
                              style: TextStyle(
                                color: _phoneVerified ? AppTheme.accentGreen : Color(0xFFFFB800),
                                fontSize: 10, fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ]),
                      ],
 
                      // Verification banner
                      if (!_phoneVerified) ...[
                        const SizedBox(height: 14),
                        GestureDetector(
                          onTap: _verifyPhone,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                            decoration: BoxDecoration(
                              color: Color(0xFFFFB800).withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Color(0xFFFFB800).withValues(alpha: 0.3)),
                            ),
                            child: const Row(mainAxisSize: MainAxisSize.min, children: [
                              Icon(Icons.warning_amber_rounded, color: Color(0xFFFFB800), size: 16),
                              SizedBox(width: 8),
                              Text('Tap to verify your phone number', style: TextStyle(color: Color(0xFFFFB800), fontSize: 13)),
                              SizedBox(width: 6),
                              Icon(Icons.arrow_forward_ios, color: Color(0xFFFFB800), size: 12),
                            ]),
                          ),
                        ),
                      ],
 
                      const SizedBox(height: 20),
 
                      // Stats
                      Row(children: [
                        _StatBox(value: '${_user['total_trips'] ?? 0}', label: 'Trips'),
                        const SizedBox(width: 10),
                        _StatBox(value: '${_user['loyalty_points'] ?? 0}', label: 'Points'),
                        const SizedBox(width: 10),
                        _StatBox(value: '₹${_user['total_money_saved'] ?? 0}', label: 'Saved'),
                      ]),
                      
                      // Home Address display
                      if (_user['address'] != null && (_user['address'] as String).isNotEmpty) ...[
                        const SizedBox(height: 16),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppTheme.surface,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppTheme.borderGlow),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.home_outlined, color: AppTheme.accentGreen, size: 20),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('Home Address', style: TextStyle(color: AppTheme.mutedTextDark, fontSize: 11)),
                                    const SizedBox(height: 2),
                                    Text(
                                      _user['address'],
                                      style: const TextStyle(color: AppTheme.softWhite, fontSize: 13, fontWeight: FontWeight.w500),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 24),
                    ]),
                  ),
 
                  // Menu
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(children: [
                      _MenuItem(
                        icon: Icons.edit_outlined,
                        color: AppTheme.accentGreen,
                        label: 'Edit profile',
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const edit.EditProfileScreen())).then((_) => _load()),
                      ),
                      _MenuItem(
                        icon: Icons.confirmation_num_outlined,
                        color: const Color(0xFF7B61FF),
                        label: 'My bookings',
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BookingsScreen())),
                      ),
                      _MenuItem(
                        icon: Icons.verified_user_outlined,
                        color: _phoneVerified ? AppTheme.accentGreen : Color(0xFFFFB800),
                        label: _phoneVerified ? 'Phone verified' : 'Verify phone number',
                        onTap: _phoneVerified ? null : _verifyPhone,
                        trailing: _phoneVerified
                            ? const Icon(Icons.check_circle, color: AppTheme.accentGreen, size: 18)
                            : const Icon(Icons.arrow_forward_ios, color: Color(0xFFFFB800), size: 14),
                      ),
                      _MenuItem(
                        icon: Icons.tune_outlined,
                        color: const Color(0xFFFFB800),
                        label: 'Travel preferences',
                        onTap: () async {
                          try {
                            await ApiService.getPreferences();
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Preferences loaded!'), backgroundColor: AppTheme.accentGreen));
                            }
                          } catch (_) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to load preferences'), backgroundColor: AppTheme.errorColor));
                            }
                          }
                        },
                      ),
                      _MenuItem(
                        icon: Icons.notifications_outlined,
                        color: AppTheme.secondaryCyan,
                        label: 'Notifications',
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No new notifications'), backgroundColor: AppTheme.accentGreen));
                        },
                      ),
                      const _MenuItem(
                        icon: Icons.info_outline,
                        color: AppTheme.mutedTextDark,
                        label: 'App version 2.0 — SmartRoute India',
                        onTap: null,
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: _logout,
                          icon: const Icon(Icons.logout, color: AppTheme.secondaryCyan, size: 18),
                          label: const Text('Logout', style: TextStyle(color: AppTheme.secondaryCyan, fontSize: 15)),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: AppTheme.secondaryCyan, width: 0.5),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ]),
                  ),
                ]),
              ),
      ),
    );
  }
}
 
class _StatBox extends StatelessWidget {
  final String value, label;
  const _StatBox({required this.value, required this.label});
 
  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppTheme.borderGlow)),
        child: Column(children: [
          Text(value, style: const TextStyle(color: AppTheme.accentGreen, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(color: AppTheme.mutedTextDark, fontSize: 11)),
        ]),
      ),
    );
  }
}
 
class _MenuItem extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final VoidCallback? onTap;
  final Widget? trailing;
  const _MenuItem({required this.icon, required this.color, required this.label, this.onTap, this.trailing});
 
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppTheme.surface, width: 0.5))),
        child: Row(children: [
          Container(
            width: 34, height: 34,
            decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(9)),
            child: Icon(icon, color: color, size: 17),
          ),
          const SizedBox(width: 14),
          Expanded(child: Text(label, style: TextStyle(color: onTap != null ? AppTheme.softWhite : AppTheme.mutedTextDark, fontSize: 14))),
          trailing ?? (onTap != null ? const Icon(Icons.chevron_right, color: Color(0x3DFFFFFF), size: 20) : const SizedBox()),
        ]),
      ),
    );
  }
}