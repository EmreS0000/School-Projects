import '../../domain/entities/place.dart';

/// Local repository for places — provides simple CRUD backed by Hive box.
abstract class LocalPlaceRepository {
  Future<List<Place>> getAllPlaces();
  Future<void> addOrUpdatePlace(Place place, {bool synced});
  Future<void> deletePlace(String id);
  Stream<Map<String, dynamic>> watchBox();
}
