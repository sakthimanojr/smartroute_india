import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';
import '../widgets/main_shell.dart';
 
class EditProfileScreen extends StatefulWidget {
  final bool isFirstTime;
  const EditProfileScreen({super.key, this.isFirstTime = false});
 
  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}
 
class _EditProfileScreenState extends State<EditProfileScreen> {
  final _nameCtrl    = TextEditingController();
  final _emailCtrl   = TextEditingController();
  final _phoneCtrl   = TextEditingController();
  final _addressCtrl = TextEditingController();
 
  bool _loading = false;
  bool _saving  = false;
  String? _error;
 
  @override
  void initState() {
    super.initState();
    _loadProfile();
  }
 
  Future<void> _loadProfile() async {
    setState(() => _loading = true);
    try {
      final data  = await ApiService.getProfile();
      final user  = data['user'] ?? {};
      final prefs = await SharedPreferences.getInstance();
      setState(() {
        _nameCtrl.text    = user['name']  ?? prefs.getString('userName')  ?? '';
        _emailCtrl.text   = user['email'] ?? prefs.getString('userEmail') ?? '';
        _phoneCtrl.text   = user['phone'] ?? prefs.getString('userPhone') ?? '';
        _addressCtrl.text = user['address'] ?? prefs.getString('userAddress') ?? '';
        _loading          = false;
      });
    } catch (_) {
      final prefs = await SharedPreferences.getInstance();
      setState(() {
        _nameCtrl.text  = prefs.getString('userName')  ?? '';
        _emailCtrl.text = prefs.getString('userEmail') ?? '';
        _phoneCtrl.text = prefs.getString('userPhone') ?? '';
        _addressCtrl.text = prefs.getString('userAddress') ?? '';
        _loading        = false;
      });
    }
  }
 
  Future<void> _save() async {
    if (_nameCtrl.text.trim().isEmpty) {
      setState(() => _error = 'Name is required');
      return;
    }
    if (_phoneCtrl.text.trim().isEmpty) {
      setState(() => _error = 'Phone number is required');
      return;
    }
    setState(() { _saving = true; _error = null; });
    try {
      await ApiService.updateProfile(
        name:    _nameCtrl.text.trim(),
        phone:   _phoneCtrl.text.trim(),
        address: _addressCtrl.text.trim(),
      );
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('userName',  _nameCtrl.text.trim());
      await prefs.setString('userEmail', _emailCtrl.text.trim());
      await prefs.setString('userPhone', _phoneCtrl.text.trim());
      await prefs.setString('userAddress', _addressCtrl.text.trim());
      await prefs.setBool('profile_complete', true);
 
      if (!mounted) return;
      if (widget.isFirstTime) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const MainShell()),
          (_) => false,
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile updated successfully'), backgroundColor: AppTheme.accentGreen),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      setState(() {
        _saving = false;
        _error  = e.toString().replaceAll('Exception: ', '');
      });
    }
  }
 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.background,
        leading: widget.isFirstTime
            ? null
            : IconButton(icon: const Icon(Icons.arrow_back, color: AppTheme.softWhite), onPressed: () => Navigator.pop(context)),
        title: Text(
          widget.isFirstTime ? 'Complete your profile' : 'Edit profile',
          style: const TextStyle(color: AppTheme.softWhite, fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppTheme.accentGreen))
          : SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (widget.isFirstTime) ...[
                      const Text(
                        'Just a few details to get started',
                        style: TextStyle(color: AppTheme.mutedText, fontSize: 14),
                      ),
                      const SizedBox(height: 24),
                    ],
 
                    // Avatar
                    Center(
                      child: Stack(
                        children: [
                          Container(
                            width: 80, height: 80,
                            decoration: BoxDecoration(
                              color: AppTheme.accentGreenLight,
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(
                                _nameCtrl.text.isNotEmpty ? _nameCtrl.text[0].toUpperCase() : 'U',
                                style: const TextStyle(color: AppTheme.accentGreen, fontSize: 32, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: 0, right: 0,
                            child: Container(
                              width: 26, height: 26,
                              decoration: const BoxDecoration(color: AppTheme.accentGreen, shape: BoxShape.circle),
                              child: const Icon(Icons.edit, color: AppTheme.softWhite, size: 14),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 28),
 
                    // Required fields
                    _label('Full name *'),
                    _field(_nameCtrl, 'Your full name', Icons.person_outline),
                    const SizedBox(height: 16),
 
                    _label('Email address *'),
                    _field(_emailCtrl, 'your@email.com', Icons.email_outlined, keyboardType: TextInputType.emailAddress),
                    const SizedBox(height: 16),
 
                    _label('Phone number *'),
                    _field(_phoneCtrl, '+91 XXXXX XXXXX', Icons.phone_outlined, keyboardType: TextInputType.phone),
                    const SizedBox(height: 20),
 
                    // Optional
                    const Text('Optional', style: TextStyle(color: AppTheme.mutedTextDark, fontSize: 12, letterSpacing: 0.5)),
                    const SizedBox(height: 10),
                    _label('Home address'),
                    _field(_addressCtrl, 'Area, City (optional)', Icons.home_outlined),
                    const SizedBox(height: 28),
 
                    if (_error != null) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: AppTheme.errorColorLight, borderRadius: BorderRadius.circular(10)),
                        child: Text(_error!, style: const TextStyle(color: AppTheme.errorColor, fontSize: 13)),
                      ),
                      const SizedBox(height: 16),
                    ],
 
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _saving ? null : _save,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.accentGreen,
                          foregroundColor: AppTheme.softWhite,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        child: _saving
                            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: AppTheme.softWhite, strokeWidth: 2))
                            : Text(widget.isFirstTime ? 'Continue' : 'Save changes',
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
 
  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(text, style: const TextStyle(color: Color(0xFFB9C4E0), fontSize: 13, fontWeight: FontWeight.w500)),
  );
 
  Widget _field(TextEditingController ctrl, String hint, IconData icon, {TextInputType? keyboardType}) {
    return Container(
      decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppTheme.borderGlow)),
      child: TextField(
        controller: ctrl,
        keyboardType: keyboardType,
        style: const TextStyle(color: AppTheme.softWhite, fontSize: 14),
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: AppTheme.mutedTextDark),
          prefixIcon: Icon(icon, color: AppTheme.mutedTextDark, size: 20),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
        ),
      ),
    );
  }
 
  @override
  void dispose() {
    _nameCtrl.dispose(); _emailCtrl.dispose();
    _phoneCtrl.dispose(); _addressCtrl.dispose();
    super.dispose();
  }
}