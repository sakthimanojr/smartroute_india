import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';
import '../widgets/main_shell.dart';
import '../theme/app_theme.dart';
import 'forgot_password_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl    = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _nameCtrl     = TextEditingController();

  bool _isLogin   = true;
  bool _loading   = false;
  String? _error;

  Future<void> _submit() async {
    setState(() { _loading = true; _error = null; });
    try {
      Map<String, dynamic> result;
      if (_isLogin) {
        result = await ApiService.login(_emailCtrl.text.trim(), _passwordCtrl.text);
      } else {
        result = await ApiService.register(_nameCtrl.text.trim(), _emailCtrl.text.trim(), _passwordCtrl.text);
      }
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', result['token']);
      await prefs.setString('userName', result['user']['name']);
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const MainShell()));
      }
    } catch (e) {
      setState(() { _error = e.toString().replaceAll('Exception: ', ''); _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 40),
              // Logo area
              Row(children: [
                Container(
                  width: 48, height: 48,
                  decoration: BoxDecoration(color: AppTheme.accentGreen.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(14)),
                  child: const Icon(Icons.route, color: AppTheme.accentGreen, size: 28),
                ),
                const SizedBox(width: 14),
                const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('SmartRoute', style: TextStyle(color: AppTheme.softWhite, fontSize: 22, fontWeight: FontWeight.bold)),
                  Text('India', style: TextStyle(color: AppTheme.accentGreen, fontSize: 14, fontWeight: FontWeight.w500)),
                ]),
              ]),
              const SizedBox(height: 48),
              Text(_isLogin ? 'Welcome back' : 'Create account',
                  style: const TextStyle(color: AppTheme.softWhite, fontSize: 26, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              Text(_isLogin ? 'Login to plan your journey' : 'Join SmartRoute India',
                  style: const TextStyle(color: AppTheme.mutedText, fontSize: 14)),
              const SizedBox(height: 32),

              if (!_isLogin) ...[
                _field('Full name', Icons.person_outline, _nameCtrl),
                const SizedBox(height: 14),
              ],
              _field('Email', Icons.email_outlined, _emailCtrl, keyboardType: TextInputType.emailAddress),
              const SizedBox(height: 14),
              _field('Password', Icons.lock_outline, _passwordCtrl, obscure: true),
              const SizedBox(height: 6),
              if (_isLogin)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const ForgotPasswordScreen()),
                      );
                    },
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(0, 0),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: const Text('Forgot Password?', style: TextStyle(color: AppTheme.accentGreen, fontSize: 13, fontWeight: FontWeight.w600)),
                  ),
                ),
              const SizedBox(height: 12),

              if (_error != null)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: Colors.red.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
                  child: Text(_error!, style: const TextStyle(color: Colors.redAccent, fontSize: 13)),
                ),

              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _loading ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.accentGreen,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: _loading
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : Text(_isLogin ? 'Login' : 'Create account', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 20),
              Center(
                child: GestureDetector(
                  onTap: () => setState(() { _isLogin = !_isLogin; _error = null; }),
                  child: RichText(text: TextSpan(
                    text: _isLogin ? "Don't have an account? " : 'Already have an account? ',
                    style: const TextStyle(color: AppTheme.mutedText, fontSize: 14),
                    children: [
                      TextSpan(
                        text: _isLogin ? 'Register' : 'Login',
                        style: const TextStyle(color: AppTheme.accentGreen, fontWeight: FontWeight.w600),
                      )
                    ],
                  )),
                ),
              ),

              // Skip login for demo
              const SizedBox(height: 16),
              Center(
                child: GestureDetector(
                  onTap: () async {
                    final navigator = Navigator.of(context);
                    final prefs = await SharedPreferences.getInstance();
                    await prefs.setString('token', 'demo_token');
                    await prefs.setString('userName', 'Demo User');
                    if (!mounted) return;
                    navigator.pushReplacement(
                      MaterialPageRoute(builder: (_) => const MainShell()));
                  },
                  child: const Text('Skip — explore as guest',
                      style: TextStyle(color: AppTheme.mutedTextDark, fontSize: 13, decoration: TextDecoration.underline)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(String hint, IconData icon, TextEditingController ctrl, {bool obscure = false, TextInputType? keyboardType}) {
    return Container(
      decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppTheme.borderGlow)),
      child: TextField(
        controller: ctrl,
        obscureText: obscure,
        keyboardType: keyboardType,
        style: const TextStyle(color: AppTheme.softWhite, fontSize: 15),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: AppTheme.mutedTextDark),
          prefixIcon: Icon(icon, color: AppTheme.mutedTextDark, size: 20),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
    );
  }
}