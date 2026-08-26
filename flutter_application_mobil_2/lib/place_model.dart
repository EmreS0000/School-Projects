import 'dart:convert';
import 'place.dart';

class PlaceModel {
  final String id;
  final String userId;
  final String name;
  final String description;
  final double latitude;
  final double longitude;
  final List<String> imageUrls;
  final DateTime createdAt;
  final bool isSynced;
  
  PlaceModel({
    required this.id,
    required this.userId,
    required this.name,
    required this.description,
    required this.latitude,
    required this.longitude,
    required this.imageUrls,
    required this.createdAt,
    this.isSynced = true,
  });

  Place toEntity() {
    return Place(
      id: id,
      userId: userId,
      name: name,
      description: description,
      latitude: latitude,
      longitude: longitude,
      imageUrls: imageUrls,
      createdAt: createdAt,
    );
  }

  static PlaceModel fromEntity(Place place) {
    return PlaceModel(
      id: place.id,
      userId: place.userId,
      name: place.name,
      description: place.description,
      latitude: place.latitude,
      longitude: place.longitude,
      imageUrls: place.imageUrls,
      createdAt: place.createdAt,
      isSynced: false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'name': name,
      'description': description,
      'latitude': latitude,
      'longitude': longitude,
      'imageUrls': jsonEncode(imageUrls),
      'createdAt': createdAt.millisecondsSinceEpoch,
      'isSynced': isSynced ? 1 : 0,
    };
  }

  factory PlaceModel.fromMap(Map<String, dynamic> map) {
    return PlaceModel(
      id: map['id'],
      userId: map['userId'],
      name: map['name'],
      description: map['description'],
      latitude: map['latitude'],
      longitude: map['longitude'],
      imageUrls: List<String>.from(jsonDecode(map['imageUrls'])),
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt']),
      isSynced: (map['isSynced'] as int) == 1,
    );
  }
}