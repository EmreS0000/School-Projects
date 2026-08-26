import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'place_provider.dart';

class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  // Default to San Francisco
  static const _initialCameraPosition = CameraPosition(
    target: LatLng(37.7749, -122.4194),
    zoom: 12,
  );

  @override
  Widget build(BuildContext context) {
    final placesAsync = ref.watch(placeListProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Map View')),
      body: placesAsync.when(
        data: (places) {
          final markers = places.map((place) {
            return Marker(
              markerId: MarkerId(place.id),
              position: LatLng(place.latitude, place.longitude),
              infoWindow: InfoWindow(
                title: place.name,
                snippet: place.description,
              ),
            );
          }).toSet();

          return GoogleMap(
            initialCameraPosition: _initialCameraPosition,
            markers: markers,
            myLocationEnabled: true,
            myLocationButtonEnabled: true,
          );
        },
        error: (err, stack) => Center(child: Text('Error: $err')),
        loading: () => const Center(child: CircularProgressIndicator()),
      ),
    );
  }
}