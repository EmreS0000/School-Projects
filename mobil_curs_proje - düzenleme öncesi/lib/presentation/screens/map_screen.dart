import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../providers/location_provider.dart';
import '../providers/place_provider.dart';
import '../../core/constants/app_constants.dart';
import '../../domain/entities/place.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _mapController = MapController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final locationProvider = context.read<LocationProvider>();
      final placeProvider = context.read<PlaceProvider>();
      
      locationProvider.getCurrentLocation();
      placeProvider.loadPublicPlaces();
    });
  }

  void _centerOnUserLocation() {
    final locationProvider = context.read<LocationProvider>();
    if (locationProvider.hasLocation) {
      final position = locationProvider.currentPosition!;
      _mapController.move(
        LatLng(position.latitude, position.longitude),
        15.0,
      );
    }
  }

  void _centerOnPlace(Place place) {
    _mapController.move(
      LatLng(place.latitude, place.longitude),
      15.0,
    );
  }

  @override
  Widget build(BuildContext context) {
    final locationProvider = context.watch<LocationProvider>();
    final placeProvider = context.watch<PlaceProvider>();

    LatLng centerLocation;
    if (locationProvider.hasLocation) {
      final position = locationProvider.currentPosition!;
      centerLocation = LatLng(position.latitude, position.longitude);
    } else {
      centerLocation = LatLng(
        AppConstants.defaultLatitude,
        AppConstants.defaultLongitude,
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Map'),
        actions: [
          if (locationProvider.hasLocation)
            IconButton(
              icon: const Icon(Icons.my_location),
              onPressed: _centerOnUserLocation,
              tooltip: 'Center on my location',
            ),
        ],
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: centerLocation,
              initialZoom: AppConstants.defaultZoom,
              minZoom: 3.0,
              maxZoom: 18.0,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.personal_place_explorer',
                maxZoom: 19,
              ),
              MarkerLayer(
                markers: _buildMarkers(
                  locationProvider,
                  placeProvider.places,
                ),
              ),
            ],
          ),
          if (locationProvider.isLoading)
            const Center(
              child: CircularProgressIndicator(),
            ),
          if (locationProvider.error != null)
            Positioned(
              top: 16,
              left: 16,
              right: 16,
              child: _buildErrorCard(locationProvider),
            ),
        ],
      ),
      floatingActionButton: locationProvider.hasLocation
          ? FloatingActionButton(
              onPressed: _centerOnUserLocation,
              tooltip: 'Center on my location',
              child: const Icon(Icons.my_location),
            )
          : FloatingActionButton(
              onPressed: () {
                locationProvider.getCurrentLocation();
              },
              tooltip: 'Get location',
              child: const Icon(Icons.location_searching),
            ),
    );
  }

  List<Marker> _buildMarkers(
    LocationProvider locationProvider,
    List<Place> places,
  ) {
    final List<Marker> markers = [];

    if (locationProvider.hasLocation) {
      final position = locationProvider.currentPosition!;
      markers.add(
        Marker(
          point: LatLng(position.latitude, position.longitude),
          width: 40,
          height: 40,
          child: const Icon(
            Icons.person_pin_circle,
            color: Colors.blue,
            size: 40,
          ),
        ),
      );
    }

    for (final place in places) {
      markers.add(
        Marker(
          point: LatLng(place.latitude, place.longitude),
          width: 50,
          height: 50,
          child: GestureDetector(
            onTap: () {
              _showPlaceInfo(place);
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.place,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.2),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Text(
                    place.title,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return markers;
  }

  Widget _buildErrorCard(LocationProvider locationProvider) {
    return Card(
      color: Colors.red.shade50,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Icon(
              Icons.error_outline,
              color: Colors.red.shade700,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Location Error',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.red.shade700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    locationProvider.error ?? 'Unknown error',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.red.shade700,
                    ),
                  ),
                ],
              ),
            ),
            if (locationProvider.permissionDenied)
              TextButton(
                onPressed: () {
                  locationProvider.getCurrentLocation();
                },
                child: const Text('Retry'),
              ),
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: () {
                locationProvider.clearError();
              },
              iconSize: 18,
            ),
          ],
        ),
      ),
    );
  }

  void _showPlaceInfo(Place place) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.place,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    place.title,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              place.description,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      _centerOnPlace(place);
                    },
                    icon: const Icon(Icons.center_focus_strong),
                    label: const Text('Center on Map'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
