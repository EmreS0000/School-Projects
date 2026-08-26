import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../providers/location_provider.dart';
import '../providers/place_provider.dart';
import '../../core/constants/app_constants.dart';
import '../../domain/entities/place.dart';
import '../providers/auth_provider.dart';
import '../providers/category_provider.dart';
import '../../core/services/routing_service.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> with TickerProviderStateMixin {
  final MapController _mapController = MapController();
  final TextEditingController _searchController = TextEditingController();
  final RoutingService _routingService = RoutingService();
  
  List<LatLng> _routePoints = [];
  bool _isRouting = false;
  Place? _selectedPlace;
  final DraggableScrollableController _sheetController = DraggableScrollableController();
  AnimationController? _mapAnimationController;

  void _animatedMapMove(LatLng destLocation, double destZoom) {
    final latTween = Tween<double>(
        begin: _mapController.camera.center.latitude,
        end: destLocation.latitude);
    final lngTween = Tween<double>(
        begin: _mapController.camera.center.longitude,
        end: destLocation.longitude);
    final zoomTween = Tween<double>(
        begin: _mapController.camera.zoom, end: destZoom);

    final animationController = AnimationController(
        duration: const Duration(milliseconds: 500), vsync: this);
    
    _mapAnimationController = animationController;
    
    final animation = CurvedAnimation(
        parent: animationController, curve: Curves.fastOutSlowIn);

    animationController.addListener(() {
      _mapController.move(
          LatLng(latTween.evaluate(animation), lngTween.evaluate(animation)),
          zoomTween.evaluate(animation));
    });

    animation.addStatusListener((status) {
      if (status == AnimationStatus.completed || status == AnimationStatus.dismissed) {
        animationController.dispose();
        _mapAnimationController = null;
      }
    });

    animationController.forward();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final locationProvider = context.read<LocationProvider>();
      final placeProvider = context.read<PlaceProvider>();
      final auth = context.read<AuthProvider>();
      
      locationProvider.getCurrentLocation();
      placeProvider.loadPublicPlaces(userId: auth.currentUserId);
      placeProvider.clearSearch();
      context.read<CategoryProvider>().loadCategories();
    });
  }

  @override
  void dispose() {
    _mapAnimationController?.dispose();
    _searchController.dispose();
    _sheetController.dispose();
    super.dispose();
  }

  void _centerOnUserLocation() {
    final locationProvider = context.read<LocationProvider>();
    if (locationProvider.hasLocation) {
      final position = locationProvider.currentPosition!;
      _animatedMapMove(
        LatLng(position.latitude, position.longitude),
        15.0,
      );
    }
  }

  void _centerOnPlace(Place place) {
    _animatedMapMove(
      LatLng(place.latitude, place.longitude),
      15.0,
    );
  }

  @override
  Widget build(BuildContext context) {
    final locationProvider = context.watch<LocationProvider>();
    final placeProvider = context.watch<PlaceProvider>();
    final categoryProvider = context.watch<CategoryProvider>();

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
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        title: const Text('Map Explorer'),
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
          // 2) FlutterMap covers full screen
          Positioned.fill(
            child: FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: centerLocation,
                initialZoom: AppConstants.defaultZoom,
                minZoom: 3.0,
                maxZoom: 18.0,
                onTap: (_, __) {
                  if (_selectedPlace != null) {
                    setState(() => _selectedPlace = null);
                  }
                },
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
                    placeProvider.filteredPublicPlaces,
                  ),
                ),
                if (_routePoints.isNotEmpty)
                  PolylineLayer(
                    polylines: [
                      Polyline(
                        points: _routePoints,
                        color: Colors.blue,
                        strokeWidth: 5,
                      ),
                    ],
                  ),
              ],
            ),
          ),

          // 1) SafeArea for UI elements
          SafeArea(
            child: Stack(
              children: [
                // Search Bar and Category Filter
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Search Bar
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                      child: Card(
                        elevation: 4,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                        child: TextField(
                          controller: _searchController,
                          onChanged: (value) => placeProvider.setSearchQuery(value),
                          decoration: InputDecoration(
                            hintText: 'Mekan veya kategori ara...',
                            prefixIcon: const Icon(Icons.search),
                            suffixIcon: placeProvider.searchQuery.isNotEmpty 
                              ? IconButton(
                                  icon: const Icon(Icons.clear),
                                  onPressed: () {
                                    _searchController.clear();
                                    placeProvider.clearSearch();
                                  },
                                )
                              : null,
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                          ),
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 8),

                    // Category Filter Bar
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          _buildCategoryChip(context, 'Tümü', placeProvider),
                          ...categoryProvider.categories.map((category) {
                            return Padding(
                              padding: const EdgeInsets.only(left: 8.0),
                              child: _buildCategoryChip(context, category.name, placeProvider),
                            );
                          }),
                        ],
                      ),
                    ),
                  ],
                ),

                // Clear Route Button
                if (_routePoints.isNotEmpty)
                  Align(
                    alignment: Alignment.topRight,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 140, right: 16),
                      child: FloatingActionButton.extended(
                        heroTag: 'clear_route',
                        onPressed: () {
                          setState(() {
                            _routePoints = [];
                          });
                        },
                        label: const Text('Rotayı Temizle'),
                        icon: const Icon(Icons.close),
                        backgroundColor: Colors.red.withOpacity(0.8),
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),

                // Zoom Controls (Align + Padding)
                Align(
                  alignment: Alignment.centerRight,
                  child: Padding(
                    padding: const EdgeInsets.only(right: 16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        FloatingActionButton.small(
                          heroTag: 'zoom_in',
                          backgroundColor: Theme.of(context).colorScheme.surface,
                          foregroundColor: Theme.of(context).colorScheme.primary,
                          onPressed: () {
                            final currentZoom = _mapController.camera.zoom;
                            if (currentZoom < 18.0) {
                              _animatedMapMove(_mapController.camera.center, currentZoom + 1);
                            }
                          },
                          child: const Icon(Icons.add),
                        ),
                        const SizedBox(height: 12),
                        FloatingActionButton.small(
                          heroTag: 'zoom_out',
                          backgroundColor: Theme.of(context).colorScheme.surface,
                          foregroundColor: Theme.of(context).colorScheme.primary,
                          onPressed: () {
                            final currentZoom = _mapController.camera.zoom;
                            if (currentZoom > 3.0) {
                              _animatedMapMove(_mapController.camera.center, currentZoom - 1);
                            }
                          },
                          child: const Icon(Icons.remove),
                        ),
                      ],
                    ),
                  ),
                ),

                // Location FAB (Align + Padding)
                Align(
                  alignment: Alignment.bottomRight,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: locationProvider.hasLocation
                        ? FloatingActionButton(
                            heroTag: 'loc_btn',
                            onPressed: _centerOnUserLocation,
                            tooltip: 'Center on my location',
                            child: const Icon(Icons.my_location),
                          )
                        : FloatingActionButton(
                            heroTag: 'loc_btn_get',
                            onPressed: () {
                              locationProvider.getCurrentLocation();
                            },
                            tooltip: 'Get location',
                            child: const Icon(Icons.location_searching),
                          ),
                  ),
                ),

                // Loading / Error Indicators (Responsive)
                if (locationProvider.isLoading)
                  const Center(child: CircularProgressIndicator()),
                
                if (locationProvider.error != null)
                  Align(
                    alignment: Alignment.topCenter,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 150, left: 16, right: 16),
                      child: _buildErrorCard(locationProvider),
                    ),
                  ),
                
                if (placeProvider.isLoading)
                  Align(
                    alignment: Alignment.topCenter,
                    child: const Padding(
                      padding: EdgeInsets.only(top: 200),
                      child: Card(
                        child: Padding(
                          padding: EdgeInsets.all(8.0),
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // 4) DraggablePlaceDetailSheet
          if (_selectedPlace != null)
            _buildDraggableSheet(_selectedPlace!),
        ],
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
          width: 80,
          height: 80,
          alignment: Alignment.topCenter,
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
    if (!mounted) return;
    setState(() {
      _selectedPlace = place;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_sheetController.isAttached) {
        _sheetController.animateTo(
          0.35,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }


  Widget _buildDraggableSheet(Place place) {
    return DraggableScrollableSheet(
      controller: _sheetController,
      initialChildSize: 0.35,
      minChildSize: 0.15,
      maxChildSize: 0.9,
      snap: true,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                spreadRadius: 5,
              ),
            ],
          ),
          child: Column(
            children: [
              // Drag Handle
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                place.title,
                                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Icon(Icons.category, size: 16, color: Colors.grey[600]),
                                  const SizedBox(width: 4),
                                  Text(
                                    place.category,
                                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => setState(() => _selectedPlace = null),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      place.description,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 24),
                    
                    // Action Buttons (Responsive Grid/Row)
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        SizedBox(
                          width: (MediaQuery.of(context).size.width - 52) / 2,
                          child: OutlinedButton.icon(
                            onPressed: () => _centerOnPlace(place),
                            icon: const Icon(Icons.center_focus_strong),
                            label: const Text('Merkezle'),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),
                        ),
                        SizedBox(
                          width: (MediaQuery.of(context).size.width - 52) / 2,
                          child: ElevatedButton.icon(
                            onPressed: () => _showRouteOptions(place),
                            icon: const Icon(Icons.directions),
                            label: const Text('Rota'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue.shade700,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),
                        ),
                        Consumer2<AuthProvider, PlaceProvider>(
                          builder: (context, auth, placeProvider, child) {
                            final currentUserId = auth.currentUserId;
                            final isOwner = currentUserId != null && (place.ownerUserId == currentUserId || place.userId == currentUserId);

                            if (currentUserId == null || isOwner) {
                              return const SizedBox.shrink();
                            }

                            return SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: () async {
                                  final success = await placeProvider.addToMyPlaces(place, currentUserId);
                                  if (!context.mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(success 
                                        ? 'Mekanlarım\'a eklendi!' 
                                        : 'Hata: Mekan eklenemedi'),
                                      backgroundColor: success ? Colors.green : Colors.red,
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.bookmark_add),
                                label: const Text('Mekanlarıma Ekle'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                                  foregroundColor: Theme.of(context).colorScheme.onPrimaryContainer,
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCategoryChip(BuildContext context, String category, PlaceProvider provider) {
    final isSelected = provider.selectedCategory == category;
    return ChoiceChip(
      label: Text(category),
      selected: isSelected,
      onSelected: (selected) {
        if (selected) {
          provider.setSelectedCategory(category);
        }
      },
      selectedColor: Theme.of(context).colorScheme.primaryContainer,
      labelStyle: TextStyle(
        color: isSelected ? Theme.of(context).colorScheme.onPrimaryContainer : null,
        fontWeight: isSelected ? FontWeight.bold : null,
      ),
    );
  }
  void _showRouteOptions(Place place) {
    if (Navigator.canPop(context)) {
      Navigator.of(context, rootNavigator: true).pop();
    }
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Ulaşım Tipi Seçin',
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _createRoute(place, 'driving'),
                    icon: const Icon(Icons.drive_eta),
                    label: const Text('Araç'),
                    style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _createRoute(place, 'walking'),
                    icon: const Icon(Icons.directions_walk),
                    label: const Text('Yaya'),
                    style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
  


  Future<void> _createRoute(Place place, String mode) async {
    if (_isRouting) return;

    if (Navigator.canPop(context)) {
      Navigator.of(context, rootNavigator: true).pop(); // Close mode sheet
    }
    
    if (!mounted) return;
    final locationProvider = context.read<LocationProvider>();
    if (!locationProvider.hasLocation) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Konumunuz alınamadı. Lütfen GPS açın.')),
      );
      return;
    }

    setState(() {
      _isRouting = true;
    });

    try {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Rota hesaplanıyor...'), duration: Duration(seconds: 1)),
      );

      final start = LatLng(
        locationProvider.currentPosition!.latitude,
        locationProvider.currentPosition!.longitude,
      );
      final end = LatLng(place.latitude, place.longitude);

      final points = await _routingService.getRoute(
        start: start,
        end: end,
        mode: mode,
      );

      if (!mounted) return;

      setState(() {
        _routePoints = points;
      });

      // Fit map to show both points
      final bounds = LatLngBounds.fromPoints([start, end]);
      _mapController.fitCamera(
        CameraFit.bounds(
          bounds: bounds,
          padding: const EdgeInsets.all(50),
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Hata: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isRouting = false;
        });
      }
    }
  }
}
