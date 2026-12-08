import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../theme/airo_theme.dart';
import '../widgets/aro_mascot.dart';

class LoginScreen extends StatefulWidget {
  final VoidCallback onGuest;
  const LoginScreen({super.key, required this.onGuest});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _email = TextEditingController();
  final TextEditingController _pass = TextEditingController();
  final TextEditingController _name = TextEditingController();
  bool _register = false;
  bool _busy = false;
  bool _hide = true;
  String? _error;
  String? _info;

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final email = _email.text.trim();
    final pass = _pass.text;
    if (!email.contains('@') || !email.contains('.')) {
      setState(() => _error = 'Masukkan email yang benar.');
      return;
    }
    if (pass.length < 6) {
      setState(() => _error = 'Kata sandi minimal 6 karakter.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
      _info = null;
    });
    final r = _register
        ? await AuthService.signUp(email, pass, _name.text.trim())
        : await AuthService.signIn(email, pass);
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (!r.ok) {
        _error = r.message;
      } else if (r.needsConfirm) {
        _info = r.message;
        _register = false;
      }
      // Jika berhasil dan sesi aktif, AuthGate otomatis pindah ke aplikasi.
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
          children: [
            const Center(child: AroMascot(mood: AroMood.happy, size: 130)),
            const SizedBox(height: 8),
            Text(
              _register ? 'Buat akun Airo' : 'Masuk ke Airo',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 4),
            const Text(
              'Biar data ruangan dan progres Aro-mu aman dan terpisah dari orang lain.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AiroColors.muted, height: 1.3),
            ),
            const SizedBox(height: 20),
            if (_register) ...[
              _field(_name, 'Nama panggilan', Icons.person_outline_rounded),
              const SizedBox(height: 10),
            ],
            _field(
              _email,
              'Email',
              Icons.mail_outline_rounded,
              keyboard: TextInputType.emailAddress,
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _pass,
              obscureText: _hide,
              decoration: _decoration('Kata sandi', Icons.lock_outline_rounded)
                  .copyWith(
                    suffixIcon: IconButton(
                      onPressed: () => setState(() => _hide = !_hide),
                      icon: Icon(
                        _hide
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                    ),
                  ),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(
                  _error!,
                  style: const TextStyle(
                    color: AiroColors.tidakSehat,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            if (_info != null)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(
                  _info!,
                  style: const TextStyle(
                    color: AiroColors.primaryDark,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _busy ? null : _submit,
              child: _busy
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.4,
                        color: Colors.white,
                      ),
                    )
                  : Text(_register ? 'Daftar' : 'Masuk'),
            ),
            TextButton(
              onPressed: _busy
                  ? null
                  : () => setState(() {
                      _register = !_register;
                      _error = null;
                      _info = null;
                    }),
              child: Text(
                _register
                    ? 'Sudah punya akun? Masuk'
                    : 'Belum punya akun? Daftar',
              ),
            ),
            const Divider(height: 28),
            OutlinedButton(
              onPressed: _busy ? null : widget.onGuest,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Text('Lanjut tanpa akun'),
            ),
            const SizedBox(height: 8),
            const Text(
              'Tanpa akun, datamu hanya tersimpan di HP ini.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: AiroColors.muted),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController c,
    String label,
    IconData icon, {
    TextInputType? keyboard,
  }) {
    return TextField(
      controller: c,
      keyboardType: keyboard,
      decoration: _decoration(label, icon),
    );
  }

  InputDecoration _decoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AiroColors.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AiroColors.line),
      ),
    );
  }
}
