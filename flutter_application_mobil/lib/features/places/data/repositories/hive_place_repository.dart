import 'package:hive/hive.dart';

import '../../domain/entities/place.dart';
import '../../domain/repositories/local_place_repository.dart';

/// Simple Hive-backed implementation for LocalPlaceRepository.
/// Stores plain maps (primitive types and lists) in the 'places' box keyed by place.id.
class HivePlaceRepository implements LocalPlaceRepository {
  final String boxName;

  HivePlaceRepository({this.boxName = 'places'});

  Future<Box> _box() async => await Hive.openBox(boxName);

  Place _fromMap(Map data) {
    return Place(
      id: data['id'] as String? ?? '',
      ownerId: data['ownerId'] as String? ?? '',
      title: data['title'] as String? ?? '',
      description: data['description'] as String? ?? '',
      isFavorite: data['isFavorite'] as bool? ?? false,
    );
  }

  Map<String, dynamic> _toMap(Place p, {bool synced = false}) => {
        'id': p.id,
        'ownerId': p.ownerId,
        'title': p.title,
        'description': p.description,
        'isFavorite': p.isFavorite,
        'synced': synced,
        'updatedAt': DateTime.now().toIso8601String(),
      };

  @override
  Future<void> addOrUpdatePlace(Place place, {bool synced = false}) async {
    final box = await _box();
    await box.put(place.id, _toMap(place, synced: synced));
  }

  @override
  Future<List<Place>> getAllPlaces() async {
    final box = await _box();
    return box.values.map((e) => _fromMap(Map.from(e as Map))).toList();
  }

  @override
  Future<void> deletePlace(String id) async {
    final box = await _box();
    await box.delete(id);
  }

  @override
  Stream<Map<String, dynamic>> watchBox() async* {
    final box = await _box();
    yield* box.watch().map((event) {
      final value = event.value as Map?;
      return Map<String, dynamic>.from(value ?? {});
    });
  }
}
