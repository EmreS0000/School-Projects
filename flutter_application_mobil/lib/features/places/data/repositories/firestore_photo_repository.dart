import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/place_photo.dart';
import '../../domain/repositories/photo_repository.dart';

class FirestorePhotoRepository implements PhotoRepository {
  final FirebaseFirestore _firestore;
  final String collection = 'place_photos';

  FirestorePhotoRepository(this._firestore);

  @override
  Future<void> addPhoto(PlacePhoto photo) async {
    await _firestore.collection(collection).doc(photo.id).set({
      'placeId': photo.placeId,
      'url': photo.url,
      'storagePath': photo.storagePath,
      'caption': photo.caption,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<List<PlacePhoto>> getPhotosForPlace(String placeId) async {
    final snapshot = await _firestore.collection(collection).where('placeId', isEqualTo: placeId).get();
    return snapshot.docs.map((d) {
      final data = d.data();
      return PlacePhoto(
        id: d.id,
        placeId: data['placeId'] as String? ?? '',
        url: data['url'] as String? ?? '',
        storagePath: data['storagePath'] as String? ?? '',
        caption: data['caption'] as String?,
      );
    }).toList();
  }
}
