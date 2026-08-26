class Rating {
  final int? id;
  final int placeId;
  final int userId;
  final String? username;
  final double rating;
  final String? comment;
  final DateTime createdAt;
  final DateTime updatedAt;

  Rating({
    this.id,
    required this.placeId,
    required this.userId,
    this.username,
    required this.rating,
    this.comment,
    required this.createdAt,
    required this.updatedAt,
  });

  Rating copyWith({
    int? id,
    int? placeId,
    int? userId,
    String? username,
    double? rating,
    String? comment,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Rating(
      id: id ?? this.id,
      placeId: placeId ?? this.placeId,
      userId: userId ?? this.userId,
      username: username ?? this.username,
      rating: rating ?? this.rating,
      comment: comment ?? this.comment,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
