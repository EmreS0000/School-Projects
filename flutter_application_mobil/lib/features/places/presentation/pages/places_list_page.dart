import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_application_mobil/core/state/sync_status.dart';
import '../../../map/presentation/pages/map_page.dart';
import '../../../camera/presentation/pages/camera_page.dart';
import '../providers/place_providers.dart';

class PlacesListPage extends ConsumerWidget {
  const PlacesListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final placesAsync = ref.watch(placesStreamProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('DiscoverMe'),
        actions: [
          Consumer(builder: (context, ref, _) {
            final syncState = ref.watch(syncStatusProvider);
            late Widget icon;
            switch (syncState) {
              case SyncState.syncing:
                icon = const Padding(
                  padding: EdgeInsets.all(12.0),
                  child: SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)),
                );
              case SyncState.error:
                icon = const Icon(Icons.sync_problem, color: Colors.red);
              case SyncState.idle:
                icon = const Icon(Icons.cloud_done, color: Colors.green);
            }
            return Row(children: [icon, const SizedBox(width: 8)]);
          }),
          IconButton(
            icon: const Icon(Icons.map),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const MapPage())),
          ),
          IconButton(
            icon: const Icon(Icons.camera_alt),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CameraPage())),
          ),
        ],
      ),
      body: placesAsync.when(
        data: (places) {
          if (places.isEmpty) return const Center(child: Text('No places yet — add one with +'));
          return ListView.separated(
            itemCount: places.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final p = places[i];
              return ListTile(
                title: Text(p.title),
                subtitle: Text(p.description),
                onTap: () {},
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('Error: $e')),
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () {},
      ),
    );
  }
}
