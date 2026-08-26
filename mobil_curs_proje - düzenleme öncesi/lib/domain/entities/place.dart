class Place {
  final int? id;
  final int? userId;
  final String title;
  final String description;
  final double latitude;
  final double longitude;
  final String? imagePath;
  final String category;
  final bool isPublic;
  final double rating;
  final DateTime createdAt;
  final DateTime updatedAt;

  Place({
    this.id,
    this.userId,
    required this.title,
    required this.description,
    required this.latitude,
    required this.longitude,
    this.imagePath,
    this.category = 'Other',
    this.isPublic = false,
    this.rating = 0.0,
    required this.createdAt,
    required this.updatedAt,
  });

  Place copyWith({
    int? id,
    int? userId,
    String? title,
    String? description,
    double? latitude,
    double? longitude,
    String? imagePath,
    String? category,
    bool? isPublic,
    double? rating,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Place(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      description: description ?? this.description,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      imagePath: imagePath ?? this.imagePath,
      category: category ?? this.category,
      isPublic: isPublic ?? this.isPublic,
      rating: rating ?? this.rating,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}


