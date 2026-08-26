import '../../domain/entities/place_photo.dart';

abstract class PhotoRepository {
  Future<void> addPhoto(PlacePhoto photo);
  Future<List<PlacePhoto>> getPhotosForPlace(String placeId);
}
