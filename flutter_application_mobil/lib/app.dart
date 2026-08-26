import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'features/places/presentation/pages/places_list_page.dart';
import 'features/places/presentation/providers/place_providers.dart';

/// App bootstrap widget.
///
/// Responsibilities:
/// - Provide top-level theming and routing
/// - Expose providers via `ProviderScope` from main
class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Ensure sync service is started when the app builds (provider starts sync in constructor)
    ref.read(syncServiceProvider);

    return MaterialApp(
      title: 'DiscoverMe',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: const Color(0xFF6750A4)),
      home: const PlacesListPage(),
    );
  }
}
