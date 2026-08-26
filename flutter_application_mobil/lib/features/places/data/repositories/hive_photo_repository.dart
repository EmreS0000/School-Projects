import 'package:hive/hive.dart';

import '../../domain/repositories/local_photo_repository.dart';

class HivePhotoRepository implements LocalPhotoRepository {
  final String boxName;

  HivePhotoRepository({this.boxName = 'place_photos'});

  Future<Box> _box() async => await Hive.openBox(boxName);

  @override
  Future<void> addLocalPhoto(Map<String, dynamic> photoData) async {
    final box = await _box();
    await box.put(photoData['id'], photoData);
  }

  @override
  Future<List<Map<String, dynamic>>> getAllLocalPhotosForPlace(String placeId) async {
    final box = await _box();
    final list = box.values.where((e) => (e as Map)['placeId'] == placeId).map((e) => Map<String, dynamic>.from(e as Map)).toList();
    return list;
  }

  @override
  Future<void> markPhotoSynced(String id, Map<String, dynamic> updatedData) async {
    final box = await _box();
    await box.put(id, updatedData);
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
