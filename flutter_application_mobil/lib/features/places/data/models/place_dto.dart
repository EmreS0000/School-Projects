import 'package:cloud_firestore/cloud_firestore.dart';

class PlaceDto {
  final String id;
  final String ownerId;
  final String title;
  final String description;
  final bool isFavorite;
  final Timestamp createdAt;

  PlaceDto({required this.id, required this.ownerId, required this.title, required this.description, required this.isFavorite, required this.createdAt});

  Map<String, dynamic> toJson() => {
        'id': id,
        'ownerId': ownerId,
        'title': title,
        'description': description,
        'isFavorite': isFavorite,
        'createdAt': createdAt,
      };

  factory PlaceDto.fromJson(Map<String, dynamic> json) => PlaceDto(
        id: json['id'] as String,
        ownerId: json['ownerId'] as String,
        title: json['title'] as String,
        description: json['description'] as String,
        isFavorite: json['isFavorite'] as bool,
        createdAt: json['createdAt'] as Timestamp,
      );
}
