import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'screens/main_nav_screen.dart';
import 'theme/airo_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');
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
      home: const MainNavScreen(),
    );
  }
}
