import 'package:club_play/providers/app_providers.dart';
import 'package:club_play/screens/home_screen.dart';
import 'package:club_play/screens/tv_ao_vivo_screen.dart';
import 'package:club_play/screens/catalogo_screen.dart';
import 'package:club_play/screens/detalhe_screen.dart';
import 'package:club_play/screens/player_screen.dart';
import 'package:club_play/screens/ajustes_screen.dart';
import 'package:club_play/services/api_service.dart';
import 'package:club_play/services/cache_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  await CacheService.init();

  runApp(
    const ProviderScope(child: ClubPlayApp()),
  );
}

class ClubPlayApp extends ConsumerWidget {
  const ClubPlayApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp.router(
      title: 'Club Play',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF0EA5E9),
          secondary: Color(0xFF22C55E),
          surface: Color(0xFF0F172A),
          background: Color(0xFF020617),
        ),
        scaffoldBackgroundColor: const Color(0xFF020617),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF0EA5E9),
          secondary: Color(0xFF22C55E),
          surface: Color(0xFF0F172A),
          background: Color(0xFF020617),
        ),
        scaffoldBackgroundColor: const Color(0xFF020617),
      ),
      themeMode: themeMode,
      routerConfig: _router,
      builder: (context, child) {
        // Remove o banner de depuração do Flutter
        return child!;
      },
    );
  }
}

final _router = GoRouter(
  routes: [
    GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
    GoRoute(path: '/tv-ao-vivo', builder: (context, state) => const TvAoVivoScreen()),
    GoRoute(path: '/catalogo', builder: (context, state) => const CatalogoScreen()),
    GoRoute(
      path: '/detalhe/:id',
      builder: (context, state) => DetalheScreen(id: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/player/:id',
      builder: (context, state) => PlayerScreen(id: state.pathParameters['id']!),
    ),
    GoRoute(path: '/ajustes', builder: (context, state) => const AjustesScreen()),
  ],
);
