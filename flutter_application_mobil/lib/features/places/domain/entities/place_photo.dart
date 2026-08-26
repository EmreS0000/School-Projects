import 'package:flutter/foundation.dart';

@immutable
class PlacePhoto {
  final String id;
  final String placeId;
  final String url;
  final String storagePath;
  final String? caption;

  const PlacePhoto({required this.id, required this.placeId, required this.url, required this.storagePath, this.caption});
}
