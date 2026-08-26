abstract class LocalPhotoRepository {
  Future<void> addLocalPhoto(Map<String, dynamic> photoData);
  Future<List<Map<String, dynamic>>> getAllLocalPhotosForPlace(String placeId);
  Future<void> markPhotoSynced(String id, Map<String, dynamic> updatedData);
  Stream<Map<String, dynamic>> watchBox();
} 