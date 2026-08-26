import '../../domain/entities/rating.dart';

class RatingModel extends Rating {
  RatingModel({
    super.id,
    required super.placeId,
    required super.userId,
    super.username,
    required super.rating,
    super.comment,
    required super.createdAt,
    required super.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'place_id': placeId,
      'user_id': userId,
      'rating': rating,
      'comment': comment,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory RatingModel.fromMap(Map<String, dynamic> map) {
    return RatingModel(
      id: map['id'] as int?,
      placeId: map['place_id'] as int,
      userId: map['user_id'] as int,
      username: map['username'] as String?, // Joined from users table
      rating: (map['rating'] as num).toDouble(),
      comment: map['comment'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }

  Rating toEntity() {
    return Rating(
      id: id,
      placeId: placeId,
      userId: userId,
      username: username,
      rating: rating,
      comment: comment,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
