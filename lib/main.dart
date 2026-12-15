import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'screens/login_screen.dart';
import 'theme/cosmic_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://dkvtxcqdlxinzpamvski.supabase.com',
    anonKey: 'sb_publishable_lKouERzS3WFlHOc8LRqSjQ_Y3rWdfcz',
  );

  runApp(const UniversoApp());
}

class UniversoApp extends StatelessWidget {
  const UniversoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Nosso Universo',
      debugShowCheckedModeBanner: false,
      theme: CosmicTheme.darkTheme,
      home: const LoginScreen(),
    );
  }
}