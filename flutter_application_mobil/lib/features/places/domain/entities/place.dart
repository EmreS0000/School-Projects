import 'package:flutter/foundation.dart';

@immutable
class Place {
  final String id;
  final String ownerId;
  final String title;
  final String description;
  final bool isFavorite;

  const Place({
    required this.id,
    required this.ownerId,
    required this.title,
    required this.description,
    this.isFavorite = false,
  });
}
