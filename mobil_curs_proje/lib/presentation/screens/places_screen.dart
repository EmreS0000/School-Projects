import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/place_provider.dart';
import '../providers/auth_provider.dart';
import 'place_detail_screen.dart';
import '../widgets/star_rating_widget.dart';
import '../../domain/entities/place.dart';

class PlacesScreen extends StatefulWidget {
  const PlacesScreen({super.key});

  @override
  State<PlacesScreen> createState() => _PlacesScreenState();
}

class _PlacesScreenState extends State<PlacesScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthProvider>();
      final placeProvider = context.read<PlaceProvider>();
      final userId = auth.currentUserId;
      if (userId != null) {
        placeProvider.loadMyPlaces(userId);
      } else {
        placeProvider.loadPlaces();
      }
      placeProvider.clearSearch();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final placeProvider = context.watch<PlaceProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Places'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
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
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide(color: Theme.of(context).colorScheme.outline),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 0),
              ),
            ),
          ),
          Expanded(
            child: placeProvider.isLoading
                ? const Center(
                    child: CircularProgressIndicator(),
                  )
                : placeProvider.error != null
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.error_outline,
                              size: 64,
                              color: Colors.red,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Error: ${placeProvider.error}',
                              style: const TextStyle(color: Colors.red),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: () {
                                final auth = context.read<AuthProvider>();
                                final userId = auth.currentUserId;
                                if (userId != null) {
                                  placeProvider.loadMyPlaces(userId);
                                } else {
                                  placeProvider.loadPlaces();
                                }
                              },
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      )
                    : (placeProvider.myPlaces.isEmpty || (placeProvider.searchQuery.isNotEmpty && placeProvider.filteredMyPlaces.isEmpty))
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  placeProvider.searchQuery.isNotEmpty ? Icons.search_off : Icons.place,
                                  size: 64,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  placeProvider.searchQuery.isNotEmpty ? 'Sonuç bulunamadı' : 'No places yet',
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  placeProvider.searchQuery.isNotEmpty 
                                    ? '"${placeProvider.searchQuery}" ile eşleşen mekan yok'
                                    : 'Add your first place to get started',
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ],
                            ),
                          )
                        : RefreshIndicator(
                            onRefresh: () async {
                              final auth = context.read<AuthProvider>();
                              final userId = auth.currentUserId;
                              if (userId != null) {
                                await placeProvider.loadMyPlaces(userId);
                              } else {
                                await placeProvider.loadPlaces();
                              }
                            },
                            child: ListView.builder(
                              itemCount: placeProvider.filteredMyPlaces.length,
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              itemBuilder: (context, index) {
                                final place = placeProvider.filteredMyPlaces[index];
                                return _buildPlaceCard(context, place);
                              },
                            ),
                          ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaceCard(BuildContext context, Place place) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Theme.of(context).colorScheme.primary,
          child: const Icon(Icons.place, color: Colors.white),
        ),
        title: Text(
          place.title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(
                  Icons.category,
                  size: 14,
                  color: Theme.of(context).colorScheme.secondary,
                ),
                const SizedBox(width: 4),
                Text(
                  place.category,
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).colorScheme.secondary,
                  ),
                ),
                const SizedBox(width: 12),
                StarRatingWidget(
                  rating: place.rating,
                  size: 14,
                ),
                const SizedBox(width: 4),
                Text(
                  place.rating.toStringAsFixed(1),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              place.description,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(
                place.isFavorite ? Icons.star : Icons.star_border,
                color: place.isFavorite ? Colors.amber : Colors.grey,
              ),
              onPressed: () {
                context.read<PlaceProvider>().toggleFavorite(place);
              },
            ),
            Icon(
              Icons.chevron_right,
              color: Theme.of(context).colorScheme.primary,
            ),
          ],
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
               builder: (context) => PlaceDetailScreen(place: place),
            ),
          );
        },
      ),
    );
  }
}
