import '../entities/place.dart';

abstract class PlaceRepository {
  Stream<List<Place>> watchPlaces({String? ownerId});
  Future<void> addPlace(Place place);
  Future<void> updatePlace(Place place);
  Future<void> deletePlace(String id);
}
