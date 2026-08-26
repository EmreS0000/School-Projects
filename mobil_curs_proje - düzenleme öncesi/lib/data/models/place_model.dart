import '../../domain/entities/place.dart';

class PlaceModel extends Place {
  PlaceModel({
    super.id,
    super.userId,
    required super.title,
    required super.description,
    required super.latitude,
    required super.longitude,
    super.imagePath,
    super.category = 'Other',
    super.isPublic = false,
    super.rating = 0.0,
    required super.createdAt,
    required super.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'owner_user_id': userId,
      'title': title,
      'description': description,
      'category': category,
      'latitude': latitude,
      'longitude': longitude,
      'image_path': imagePath,
      'is_public': isPublic ? 1 : 0,
      'rating': rating,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory PlaceModel.fromMap(Map<String, dynamic> map) {
    final int? owner = map['owner_user_id'] as int? ?? map['user_id'] as int?;
    return PlaceModel(
      id: map['id'] as int?,
      userId: owner,
      title: map['title'] as String,
      description: map['description'] as String,
      latitude: (map['latitude'] as num).toDouble(),
      longitude: (map['longitude'] as num).toDouble(),
      imagePath: map['image_path'] as String?,
      category: map['category'] as String? ?? 'Other',
      isPublic: (map['is_public'] as int?) == 1,
      rating: (map['rating'] as num?)?.toDouble() ?? 0.0,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }

  Place toEntity() {
    return Place(
      id: id,
      userId: userId,
      title: title,
      description: description,
      latitude: latitude,
      longitude: longitude,
      imagePath: imagePath,
      category: category,
      isPublic: isPublic,
      rating: rating,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}


