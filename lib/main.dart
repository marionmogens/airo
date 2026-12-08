import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'screens/login_screen.dart';
import 'screens/main_nav_screen.dart';
import 'services/auth_service.dart';
import 'services/storage_service.dart';
import 'theme/airo_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');
  await AuthService.init();
  runApp(const AiroApp());
}

class AiroApp extends StatelessWidget {
  const AiroApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Airo',
      debugShowCheckedModeBanner: false,
      theme: buildAiroTheme(),
      home: const AuthGate(),
    );
  }
}

/// Memilih layar awal: login (jika Supabase aktif), atau langsung aplikasi.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  StreamSubscription<dynamic>? _sub;
  bool _guest = false;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    if (AuthService.enabled) {
      _sub = AuthService.changes.listen((_) {
        if (mounted) setState(() {});
      });
    }
    _loadGuest();
  }

  Future<void> _loadGuest() async {
    final g = await StorageService.readGuest();
    if (!mounted) return;
    setState(() {
      _guest = g;
      _loaded = true;
    });
  }

  Future<void> _setGuest(bool v) async {
    await StorageService.writeGuest(v);
    if (!mounted) return;
    setState(() => _guest = v);
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!AuthService.enabled) {
      return const MainNavScreen(userId: 'guest');
    }
    if (!_loaded) {
      return const Scaffold(body: SizedBox.shrink());
    }
    final user = AuthService.user;
    if (user != null) {
      return MainNavScreen(
        key: ValueKey(user.id),
        userId: user.id,
        email: user.email,
        onSignOut: () async {
          await _setGuest(false);
          await AuthService.signOut();
        },
      );
    }
    if (_guest) {
      return MainNavScreen(
        key: const ValueKey('guest'),
        userId: 'guest',
        onLogin: () => _setGuest(false),
      );
    }
    return LoginScreen(onGuest: () => _setGuest(true));
  }
}
