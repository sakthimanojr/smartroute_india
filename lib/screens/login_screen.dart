import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';
import '../widgets/main_shell.dart';
import '../theme/app_theme.dart';
import 'forgot_password_screen.dart';
import 'register_otp_screen.dart';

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
  bool _obscurePassword = true;
  String? _error;

  // Password strength helper state
  String _passwordStrength = '';
  Color _strengthColor = Colors.grey;

  @override
  void initState() {
    super.initState();
    _passwordCtrl.addListener(_onPasswordChanged);
  }

  @override
  void dispose() {
    _passwordCtrl.removeListener(_onPasswordChanged);
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _nameCtrl.dispose();
    super.dispose();
  }

  bool _isValidEmail(String email) {
    return RegExp(r"^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$").hasMatch(email);
  }

  bool _isStrongPassword(String password) {
    return RegExp(r"^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[!@#\$&*~._%-]).{8,}$").hasMatch(password);
  }

  void _onPasswordChanged() {
    final password = _passwordCtrl.text;
    if (password.isEmpty) {
      setState(() { _passwordStrength = ''; });
      return;
    }
    
    if (password.length < 8) {
      setState(() {
        _passwordStrength = 'Too short (min 8 characters)';
        _strengthColor = Colors.redAccent;
      });
      return;
    }

    bool hasUpper = RegExp(r'[A-Z]').hasMatch(password);
    bool hasLower = RegExp(r'[a-z]').hasMatch(password);
    bool hasDigit = RegExp(r'\d').hasMatch(password);
    bool hasSpecial = RegExp(r'[!@#\$&*~._%-]').hasMatch(password);

    int score = 0;
    if (hasUpper) score++;
    if (hasLower) score++;
    if (hasDigit) score++;
    if (hasSpecial) score++;

    setState(() {
      if (score < 4) {
        _passwordStrength = 'Medium (add upper, lower, digit or symbol)';
        _strengthColor = Colors.orangeAccent;
      } else {
        _passwordStrength = 'Strong password!';
        _strengthColor = AppTheme.accentGreen;
      }
    });
  }

  Future<void> _submit() async {
    final email = _emailCtrl.text.trim();
    final password = _passwordCtrl.text;

    if (email.isEmpty || password.isEmpty) {
      setState(() { _error = 'Please fill out all fields'; });
      return;
    }

    if (!_isValidEmail(email)) {
      setState(() { _error = 'Invalid email format (e.g., user@example.com)'; });
      return;
    }

    setState(() { _loading = true; _error = null; });

    try {
      if (_isLogin) {
        final result = await ApiService.login(email, password);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', result['token']);
        await prefs.setString('userName', result['user']['name'] ?? 'Traveller');
        await prefs.setString('userEmail', result['user']['email'] ?? email);
        if (mounted) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const MainShell()));
        }
      } else {
        // Enforce strong password on register
        if (!_isStrongPassword(password)) {
          throw Exception('Password must be at least 8 characters, include uppercase, lowercase, digit, and symbol.');
        }

        // Call backend to send verification OTP
        await ApiService.sendSignupOtp(email, password);
        setState(() { _loading = false; });

        if (mounted) {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => RegisterOtpScreen(email: email),
            ),
          );
        }
      }
    } catch (e) {
      setState(() { 
        _error = e.toString().replaceAll('Exception: ', ''); 
        _loading = false; 
      });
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
              Text(_isLogin ? 'Login to plan your journey' : 'Verify email and build your profile',
                  style: const TextStyle(color: AppTheme.mutedText, fontSize: 14)),
              const SizedBox(height: 32),

              _field('Email', Icons.email_outlined, _emailCtrl, keyboardType: TextInputType.emailAddress),
              const SizedBox(height: 14),
              _field('Password', Icons.lock_outline, _passwordCtrl, obscure: _obscurePassword, isPassword: true, onToggleObscure: () => setState(() => _obscurePassword = !_obscurePassword)),
              
              // Password strength indicator for registration
              if (!_isLogin && _passwordStrength.isNotEmpty) ...[
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    _passwordStrength,
                    style: TextStyle(color: _strengthColor, fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
              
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
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: Colors.red.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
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
                      : Text(_isLogin ? 'Login' : 'Send Verification Code', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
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
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(String hint, IconData icon, TextEditingController ctrl, {
    bool obscure = false, 
    TextInputType? keyboardType,
    bool isPassword = false,
    VoidCallback? onToggleObscure,
  }) {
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
          suffixIcon: isPassword
              ? IconButton(
                  icon: Icon(
                    obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                    color: AppTheme.mutedTextDark,
                    size: 20,
                  ),
                  onPressed: onToggleObscure,
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
    );
  }
}