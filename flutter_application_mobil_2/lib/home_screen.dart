import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'place_provider.dart';
import 'auth_provider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final placesAsync = ref.watch(placeListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('DiscoverMe'),
        actions: [
          IconButton(
            icon: const Icon(Icons.map),
            onPressed: () => context.go('/map'),
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => context.go('/add-place'),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => ref.read(signOutProvider.future),
          ),
        ],
      ),
      body: placesAsync.when(
        data: (places) {
          if (places.isEmpty) {
            return const Center(child: Text('No places found. Add one!'));
          }
          return ListView.builder(
            itemCount: places.length,
            itemBuilder: (context, index) {
              final place = places[index];
              final imagePath = place.imageUrls.isNotEmpty ? place.imageUrls.first : null;
              final isRemote = imagePath != null && imagePath.startsWith('http');
              
              return ListTile(
                onTap: () => context.go('/detail', extra: place),
                title: Text(place.name),
                subtitle: Text(place.description),
                leading: imagePath != null
                    ? CircleAvatar(
                        backgroundImage: isRemote 
                            ? NetworkImage(imagePath) as ImageProvider
                            : FileImage(File(imagePath)),
                      )
                    : const CircleAvatar(
                        child: Icon(Icons.place),
                      ),
                trailing: const Icon(Icons.chevron_right),
              );
            },
          );
        },
        error: (err, stack) => Center(
          child: Text('Error: $err'),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
      ),
    );
  }
}