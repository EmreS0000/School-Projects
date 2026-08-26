import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'presentation/screens/home_screen.dart';
import 'presentation/screens/spot_detail_screen.dart';
import 'presentation/screens/spot_list_screen.dart';
import 'presentation/screens/spot_create_screen.dart';
import 'core/theme/app_theme.dart';

void main() {
  runApp(const ProviderScope(child: MainApp()));
}

final _router = GoRouter(routes: [
  GoRoute(path: '/', name: 'home', builder: (c, s) => const HomeScreen()),
  GoRoute(path: '/spots', name: 'spots', builder: (c, s) => const SpotListScreen()),
  GoRoute(path: '/spots/new', name: 'spot_create', builder: (c, s) => const SpotCreateScreen()),
  GoRoute(path: '/spot/:id', name: 'spot', builder: (c, s) {
    final id = int.tryParse(s.params['id'] ?? '0') ?? 0;
    return SpotDetailScreen(spotId: id);
  }),
]);

class MainApp extends ConsumerWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: _router,
    );
  }
}
