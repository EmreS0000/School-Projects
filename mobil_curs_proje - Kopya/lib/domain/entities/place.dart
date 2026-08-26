class Place {
  final int? id;
  final String title;
  final String description;
  final double latitude;
  final double longitude;
  final String? imagePath;
  final String category;
  final double rating;
  final DateTime createdAt;
  final DateTime updatedAt;

  Place({
    this.id,
    required this.title,
    required this.description,
    required this.latitude,
    required this.longitude,
    this.imagePath,
    this.category = 'Other',
    this.rating = 0.0,
    required this.createdAt,
    required this.updatedAt,
  });

  Place copyWith({
    int? id,
    String? title,
    String? description,
    double? latitude,
    double? longitude,
    String? imagePath,
    String? category,
    double? rating,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Place(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      imagePath: imagePath ?? this.imagePath,
      category: category ?? this.category,
      rating: rating ?? this.rating,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}


