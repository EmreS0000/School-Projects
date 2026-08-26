import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/place_provider.dart';
import '../providers/rating_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/category_provider.dart';
import '../widgets/star_rating_widget.dart';
import '../widgets/place_map_preview.dart';
import '../../domain/entities/place.dart';
import '../../domain/entities/rating.dart';
import '../../core/constants/app_constants.dart';

class PlaceDetailScreen extends StatefulWidget {
  final Place place;

  const PlaceDetailScreen({
    super.key,
    required this.place,
  });

  @override
  State<PlaceDetailScreen> createState() => _PlaceDetailScreenState();
}

class _PlaceDetailScreenState extends State<PlaceDetailScreen> {
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late TextEditingController _categoryController;
  final TextEditingController _reviewController = TextEditingController();
  
  double _userRating = 0.0;
  bool _isEditing = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.place.title);
    _descriptionController = TextEditingController(text: widget.place.description);
    _categoryController = TextEditingController(text: widget.place.category);
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RatingProvider>().loadRatingsForPlace(widget.place.id!);
      context.read<CategoryProvider>().loadCategories();
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _categoryController.dispose();
    _reviewController.dispose();
    super.dispose();
  }

  Future<void> _submitReview() async {
    if (_userRating == 0) {
      _showSnackBar('Please select a rating');
      return;
    }

    final auth = context.read<AuthProvider>();
    if (!auth.isAuthenticated) {
      _showSnackBar('Please login to submit a review');
      return;
    }

    final rating = Rating(
      placeId: widget.place.id!,
      userId: auth.currentUserId!,
      rating: _userRating,
      comment: _reviewController.text.trim(),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    final newAvg = await context.read<RatingProvider>().submitRating(rating, auth.currentUserId!);
    if (!mounted) return;

    if (newAvg != null) {
      // Update local place entity in PlaceProvider for real-time UI across screens
      final placeProvider = context.read<PlaceProvider>();
      placeProvider.updatePlaceLocally(widget.place.copyWith(rating: newAvg));
      
      _reviewController.clear();
      setState(() => _userRating = 0.0);
      _showSnackBar('Review submitted successfully');
    }
  }

  Future<void> _updatePlace() async {
    if (_titleController.text.trim().isEmpty) {
      _showSnackBar('Title cannot be empty');
      return;
    }

    if (_descriptionController.text.trim().isEmpty) {
      _showSnackBar('Description cannot be empty');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final updatedPlace = widget.place.copyWith(
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      category: _categoryController.text.trim(),
      updatedAt: DateTime.now(),
    );

    final placeProvider = context.read<PlaceProvider>();
    final success = await placeProvider.updatePlace(updatedPlace);

    if (!mounted) return;

    setState(() {
      _isLoading = false;
      _isEditing = false;
    });

    if (success) {
      _showSnackBar('Place updated successfully');
    } else {
      _showSnackBar('Failed to update place: ${placeProvider.error}');
    }
  }

  Future<void> _deletePlace() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Place'),
        content: const Text('Are you sure you want to delete this place?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              foregroundColor: Colors.red,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      if (!mounted) return;
      
      final placeProvider = context.read<PlaceProvider>();
      
      setState(() {
        _isLoading = true;
      });

      final success = await placeProvider.deletePlace(widget.place.id!);

      if (!mounted) return;
      
      setState(() {
        _isLoading = false;
      });

      if (success) {
        Navigator.pop(context);
        _showSnackBar('Place deleted successfully');
      } else {
        _showSnackBar('Failed to delete place: ${placeProvider.error}');
      }
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void _showImageFullScreen(String imagePath) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Stack(
          children: [
            Center(
              child: InteractiveViewer(
                child: Image.file(
                  File(imagePath),
                  fit: BoxFit.contain,
                ),
              ),
            ),
            Positioned(
              top: 40,
              right: 20,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white),
                onPressed: () => Navigator.pop(context),
                style: IconButton.styleFrom(
                  backgroundColor: Colors.black54,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ratingProvider = context.watch<RatingProvider>();
    final auth = context.watch<AuthProvider>();
    
    // Check if place.rating changed (e.g. from local update) - might need a more robust way 
    // but the place entity in widget holds current snapshot. 
    // Ideally we'd watch the place from PlaceProvider by ID.
    final currentPlace = context.watch<PlaceProvider>().places.firstWhere(
      (p) => p.id == widget.place.id, 
      orElse: () => widget.place
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Place Details'),
        actions: [
          if (_isEditing)
            IconButton(
              icon: const Icon(Icons.check),
              onPressed: _isLoading ? null : _updatePlace,
            )
          else ...[
            Consumer2<AuthProvider, PlaceProvider>(
              builder: (context, auth, placeProvider, child) {
                final currentUserId = auth.currentUserId;
                final isOwner = currentUserId != null && (currentPlace.ownerUserId == currentUserId || currentPlace.userId == currentUserId);

                if (currentUserId == null || isOwner) {
                  return IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: () {
                      setState(() {
                        _isEditing = true;
                      });
                    },
                  );
                }

                return IconButton(
                  icon: const Icon(Icons.bookmark_add_outlined),
                  onPressed: _isLoading 
                    ? null 
                    : () async {
                        setState(() => _isLoading = true);
                        final success = await placeProvider.addToMyPlaces(currentPlace, currentUserId);
                        setState(() => _isLoading = false);
                        if (!context.mounted) return;
                        _showSnackBar(success ? 'Added to your places!' : 'Failed to add');
                      },
                  tooltip: 'Add to my places',
                );
              },
            ),
            if (auth.currentUserId != null && 
               (currentPlace.ownerUserId == auth.currentUserId || 
                currentPlace.userId == auth.currentUserId))
              IconButton(
                icon: const Icon(Icons.delete),
                onPressed: _isLoading ? null : _deletePlace,
              ),
          ],
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_isEditing) ...[
                    TextField(
                      controller: _titleController,
                      decoration: const InputDecoration(
                        labelText: 'Title',
                        border: OutlineInputBorder(),
                      ),
                      enabled: _isEditing,
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _descriptionController,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 3,
                      enabled: _isEditing,
                    ),
                    const SizedBox(height: 16),
                    Consumer<CategoryProvider>(
                      builder: (context, catProvider, child) {
                        final items = catProvider.categories.map((c) => c.name).toList();
                        if (!_categoryController.text.isEmpty && !items.contains(_categoryController.text)) {
                          items.insert(0, _categoryController.text);
                        }
                        return DropdownButtonFormField<String>(
                          value: _categoryController.text.isEmpty ? null : _categoryController.text,
                          decoration: const InputDecoration(
                            labelText: 'Category',
                            border: OutlineInputBorder(),
                          ),
                          items: items.map((category) {
                            return DropdownMenuItem(
                              value: category,
                              child: Text(category),
                            );
                          }).toList(),
                          onChanged: _isEditing
                              ? (value) {
                                  if (value != null) {
                                    setState(() {
                                      _categoryController.text = value;
                                    });
                                  }
                                }
                              : null,
                        );
                      },
                    ),
                  ] else ...[
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        currentPlace.title,
                                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.category,
                                            size: 16,
                                            color: Theme.of(context).colorScheme.secondary,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            currentPlace.category,
                                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                              color: Theme.of(context).colorScheme.secondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: Theme.of(context).colorScheme.primaryContainer,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Column(
                                    children: [
                                      StarRatingWidget(
                                        rating: currentPlace.rating,
                                        size: 24,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        currentPlace.rating.toStringAsFixed(1),
                                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                          fontWeight: FontWeight.bold,
                                          color: Theme.of(context).colorScheme.onPrimaryContainer,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    
                    // Add to My Places Prominent Button
                    if (auth.isAuthenticated && 
                        currentPlace.ownerUserId != auth.currentUserId && 
                        currentPlace.userId != auth.currentUserId)
                      Padding(
                        padding: const EdgeInsets.only(top: 16.0),
                        child: SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                              foregroundColor: Theme.of(context).colorScheme.onPrimaryContainer,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                            onPressed: _isLoading 
                              ? null 
                              : () async {
                                  setState(() => _isLoading = true);
                                  final success = await context.read<PlaceProvider>().addToMyPlaces(currentPlace, auth.currentUserId!);
                                  setState(() => _isLoading = false);
                                  if (!context.mounted) return;
                                  _showSnackBar(success ? 'Mekanlarım\'a başarıyla eklendi!' : 'Hata: Mekan eklenemedi');
                                },
                            icon: const Icon(Icons.bookmark_add),
                            label: const Text('Benim Mekanlarıma Ekle', style: TextStyle(fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ),

                    const SizedBox(height: 24),
                    if (currentPlace.imagePath != null && currentPlace.imagePath!.isNotEmpty) ...[
                      const Text(
                        'Photo Gallery',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      GestureDetector(
                        onTap: () => _showImageFullScreen(currentPlace.imagePath!),
                        child: Container(
                          height: 250,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.file(
                              File(currentPlace.imagePath!),
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  color: Colors.grey[300],
                                  child: const Center(
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(Icons.broken_image, size: 48),
                                        SizedBox(height: 8),
                                        Text('Image not found'),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                    const Text(
                      'Notes',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: SizedBox(
                          width: double.infinity,
                          child: Text(
                            currentPlace.description,
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Location Preview',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    PlaceMapPreview(place: currentPlace),
                    const SizedBox(height: 12),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.location_on,
                                  size: 18,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Coordinates',
                                  style: Theme.of(context).textTheme.titleSmall,
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Latitude: ${currentPlace.latitude.toStringAsFixed(6)}',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            Text(
                              'Longitude: ${currentPlace.longitude.toStringAsFixed(6)}',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    
                    // User Reviews Section
                    const Text(
                      'User Reviews',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    
                    // Add Review Form
                    if (auth.isAuthenticated) ...[
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Write a review', style: TextStyle(fontWeight: FontWeight.bold)),
                              const SizedBox(height: 8),
                              Center(
                                child: StarRatingWidget(
                                  rating: _userRating,
                                  size: 30,
                                  onRatingChanged: (newRating) => setState(() => _userRating = newRating),
                                ),
                              ),
                              const SizedBox(height: 8),
                              TextField(
                                controller: _reviewController,
                                decoration: const InputDecoration(
                                  hintText: 'Share your thoughts...',
                                  border: OutlineInputBorder(),
                                ),
                                maxLines: 2,
                              ),
                              const SizedBox(height: 8),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: ratingProvider.isLoading ? null : _submitReview,
                                  child: const Text('Submit Review'),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                    
                    // Reviews List
                    if (ratingProvider.isLoading && ratingProvider.ratings.isEmpty)
                      const Center(child: CircularProgressIndicator())
                    else if (ratingProvider.ratings.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 20),
                        child: Center(child: Text('No reviews yet. Be the first to rate!')),
                      )
                    else
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: ratingProvider.ratings.length,
                        itemBuilder: (context, index) {
                          final rating = ratingProvider.ratings[index];
                          final isMyRating = rating.userId == auth.currentUserId;
                          
                          return Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              title: Row(
                                children: [
                                  Text(rating.username ?? 'User', style: const TextStyle(fontWeight: FontWeight.bold)),
                                  const Spacer(),
                                  StarRatingWidget(rating: rating.rating, size: 14),
                                ],
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (rating.comment != null && rating.comment!.isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 4),
                                      child: Text(rating.comment!),
                                    ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _formatDate(rating.createdAt),
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                              trailing: isMyRating ? Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit_note, size: 20),
                                    onPressed: () {
                                      setState(() {
                                        _userRating = rating.rating;
                                        _reviewController.text = rating.comment ?? '';
                                      });
                                    },
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline, size: 20, color: Colors.red),
                                    onPressed: () async {
                                      final confirm = await showDialog<bool>(
                                        context: context,
                                        builder: (ctx) => AlertDialog(
                                          title: const Text('Delete Review'),
                                          content: const Text('Are you sure you want to delete your review?'),
                                          actions: [
                                            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                                            TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete', style: TextStyle(color: Colors.red))),
                                          ],
                                        ),
                                      );
                                      if (confirm == true && mounted) {
                                        final newAvg = await context.read<RatingProvider>().deleteRating(
                                          rating.id!, 
                                          widget.place.id!,
                                          auth.currentUserId!,
                                        );
                                        if (newAvg != null && mounted) {
                                          context.read<PlaceProvider>().updatePlaceLocally(widget.place.copyWith(rating: newAvg));
                                          _showSnackBar('Review deleted');
                                        }
                                      }
                                    },
                                  ),
                                ],
                              ) : null,
                            ),
                          );
                        },
                      ),
                    
                    const SizedBox(height: 24),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.info_outline,
                                  size: 18,
                                  color: Theme.of(context).colorScheme.secondary,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Information',
                                  style: Theme.of(context).textTheme.titleSmall,
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Created',
                                        style: Theme.of(context).textTheme.bodySmall,
                                      ),
                                      Text(
                                        _formatDate(currentPlace.createdAt),
                                        style: Theme.of(context).textTheme.bodyMedium,
                                      ),
                                    ],
                                  ),
                                ),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Updated',
                                        style: Theme.of(context).textTheme.bodySmall,
                                      ),
                                      Text(
                                        _formatDate(currentPlace.updatedAt),
                                        style: Theme.of(context).textTheme.bodyMedium,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }
}
