import '../../domain/entities/place.dart';

class PlaceModel extends Place {
  PlaceModel({
    int? id,
    required int userId,
    int? ownerUserId,
    required String title,
    required String description,
    required double latitude,
    required double longitude,
    String? imagePath,
    String category = 'Other',
    bool isPublic = false,
    bool isFavorite = false,
    double rating = 0.0,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : super(
          id: id,
          userId: userId,
          ownerUserId: ownerUserId,
          title: title,
          description: description,
          latitude: latitude,
          longitude: longitude,
          imagePath: imagePath,
          category: category,
          isPublic: isPublic,
          isFavorite: isFavorite,
          rating: rating,
          createdAt: createdAt,
          updatedAt: updatedAt,
        );

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'owner_user_id': ownerUserId ?? userId,
      'title': title,
      'description': description,
      'category': category,
      'latitude': latitude,
      'longitude': longitude,
      'image_path': imagePath,
      'is_public': isPublic ? 1 : 0,
      'is_favorite': isFavorite ? 1 : 0,
      'rating': rating,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory PlaceModel.fromMap(Map<String, dynamic> map) {
    return PlaceModel(
      id: map['id'] as int?,
      userId: map['user_id'] as int,
      ownerUserId: map['owner_user_id'] as int?,
      title: map['title'] as String,
      description: map['description'] as String,
      latitude: (map['latitude'] as num).toDouble(),
      longitude: (map['longitude'] as num).toDouble(),
      imagePath: map['image_path'] as String?,
      category: map['category'] as String? ?? 'Other',
      isPublic: (map['is_public'] as int?) == 1,
      isFavorite: (map['is_favorite'] as int?) == 1,
      rating: (map['rating'] as num?)?.toDouble() ?? 0.0,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }

  Place toEntity() {
    return Place(
      id: id,
      userId: userId,
      ownerUserId: ownerUserId,
      title: title,
      description: description,
      latitude: latitude,
      longitude: longitude,
      imagePath: imagePath,
      category: category,
      isPublic: isPublic,
      isFavorite: isFavorite,
      rating: rating,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}


