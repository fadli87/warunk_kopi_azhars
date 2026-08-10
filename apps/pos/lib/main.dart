import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:data/data.dart'; // Nanti export Supabase dari data package

import 'src/features/menu/presentation/menu_grid_screen.dart';

import 'src/features/auth/presentation/login_screen.dart';
import 'src/features/auth/application/auth_controller.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await dotenv.load(fileName: ".env");
  
  await Supabase.initialize(
    url: dotenv.env['SUPABASE_URL']!,
    anonKey: dotenv.env['SUPABASE_ANON_KEY']!,
  );

  runApp(
    const ProviderScope(
      child: PosApp(),
    ),
  );
}

class PosApp extends ConsumerWidget {
  const PosApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);

    return MaterialApp(
      title: 'Warunk Kopi Azhars - POS',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF8B5A2B), // Kopi brown
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      home: authState.when(
        data: (staff) {
          if (staff == null) {
            return const LoginScreen();
          }
          return const MenuGridScreen();
        },
        loading: () => const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
        error: (error, stack) => const LoginScreen(),
      ),
      debugShowCheckedModeBanner: false,
    );
  }
}
