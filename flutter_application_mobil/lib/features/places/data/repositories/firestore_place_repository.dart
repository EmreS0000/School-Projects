import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/place.dart';
import '../../domain/repositories/place_repository.dart';

/// Firestore implementation of [PlaceRepository].
///
/// Responsibilities:
/// - Map Firestore documents to domain [Place] entities
/// - Provide stream / operations to the rest of the app
/// Note: This class intentionally keeps logic simple — mapping and
/// data transformation occurs here; business rules live in the domain layer.
class FirestorePlaceRepository implements PlaceRepository {
  final FirebaseFirestore _firestore;
  final String collection = 'places';

  FirestorePlaceRepository(this._firestore);

  @override
  Stream<List<Place>> watchPlaces({String? ownerId}) {
    Query q = _firestore.collection(collection);
    if (ownerId != null) q = q.where('ownerId', isEqualTo: ownerId);
    return q.snapshots().map((snapshot) => snapshot.docs.map((d) {
          final Map<String, dynamic>? data = d.data() as Map<String, dynamic>?;
          return Place(
            id: d.id,
            ownerId: data?['ownerId'] as String? ?? '',
            title: data?['title'] as String? ?? '',
            description: data?['description'] as String? ?? '',
            isFavorite: data?['isFavorite'] as bool? ?? false,
          );
        }).toList());
  }

  @override
  Future<void> addPlace(Place place) async {
    await _firestore.collection(collection).doc(place.id).set({
      'ownerId': place.ownerId,
      'title': place.title,
      'description': place.description,
      'isFavorite': place.isFavorite,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> deletePlace(String id) async {
    await _firestore.collection(collection).doc(id).delete();
  }

  @override
  Future<void> updatePlace(Place place) async {
    await _firestore.collection(collection).doc(place.id).update({
      'title': place.title,
      'description': place.description,
      'isFavorite': place.isFavorite,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
