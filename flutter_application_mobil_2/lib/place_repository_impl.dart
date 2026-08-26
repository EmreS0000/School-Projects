import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'failures.dart';
import 'place.dart';
import 'i_place_repository.dart';
import 'place_model.dart';
import 'sqlite_helper.dart';

@LazySingleton(as: IPlaceRepository)
class PlaceRepositoryImpl implements IPlaceRepository {
  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;
  final SQLiteHelper _sqlite;

  PlaceRepositoryImpl(this._firestore, this._storage, this._sqlite);

  @override
  Future<Either<Failure, List<Place>>> getPlaces() async {
    try {
      // 1. Try to fetch from Local DB first (Single Source of Truth for UI)
      final localData = await _sqlite.query('places');
      final localPlaces = localData.map((e) => PlaceModel.fromMap(e)).toList();
      
      if (localPlaces.isNotEmpty) {
        // Trigger background sync if needed, but return local data immediately
        _syncFromRemote(); 
        return right(localPlaces.map((e) => e.toEntity()).toList());
      }

      // 2. If empty, fetch from Remote
      return await _syncFromRemote();
    } catch (e) {
      return left(Failure.unexpected(e.toString()));
    }
  }

  Future<Either<Failure, List<Place>>> _syncFromRemote() async {
    try {
      final snapshot = await _firestore.collection('places').get();
      final remotePlaces = snapshot.docs.map((doc) {
        final data = doc.data();
        return PlaceModel(
          id: doc.id,
          userId: data['userId'],
          name: data['name'],
          description: data['description'],
          latitude: (data['latitude'] as num).toDouble(),
          longitude: (data['longitude'] as num).toDouble(),
          imageUrls: List<String>.from(data['imageUrls'] ?? []),
          createdAt: (data['createdAt'] as Timestamp).toDate(),
          isSynced: true,
        );
      }).toList();

      // Clear local cache and replace with remote (simple strategy)
      // In production, you'd merge.
      for (var place in remotePlaces) {
        await _sqlite.insert('places', place.toMap());
      }

      return right(remotePlaces.map((e) => e.toEntity()).toList());
    } catch (e) {
      // If remote fails, we might still have local data, but here we assume we wanted fresh data
      return left(Failure.serverError(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> addPlace(Place place, List<File> images) async {
    try {
      // 1. Update place with local image paths for offline access
      final localImagePaths = images.map((f) => f.path).toList();
      final placeWithImages = place.copyWith(imageUrls: localImagePaths);

      // 2. Save to Local DB immediately
      final placeModel = PlaceModel.fromEntity(placeWithImages);
      await _sqlite.insert('places', placeModel.toMap());

      // 3. Trigger sync (Fire & Forget)
      syncPlaces();
      
      return right(unit);
    } catch (e) {
      return left(Failure.unexpected(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> syncPlaces() async {
    try {
      // 1. Find unsynced places
      final unsyncedData = await _sqlite.query('places');
      final unsyncedPlaces = unsyncedData
          .map((e) => PlaceModel.fromMap(e))
          .where((p) => !p.isSynced)
          .toList();

      for (var place in unsyncedPlaces) {
        List<String> remoteUrls = [];
        
        // 2. Upload Images
        for (var localPath in place.imageUrls) {
          if (!localPath.startsWith('http')) {
            final file = File(localPath);
            if (file.existsSync()) {
              final ref = _storage.ref().child('places/${place.id}/${DateTime.now().millisecondsSinceEpoch}.jpg');
              await ref.putFile(file);
              final url = await ref.getDownloadURL();
              remoteUrls.add(url);
            }
          } else {
            remoteUrls.add(localPath);
          }
        }

        // 3. Upload to Firestore
        final remoteData = place.toMap();
        remoteData['imageUrls'] = remoteUrls;
        remoteData['createdAt'] = Timestamp.fromDate(place.createdAt);
        remoteData.remove('isSynced'); // Don't send this flag to remote

        await _firestore.collection('places').doc(place.id).set(remoteData);

        // 4. Mark as Synced locally
        final syncedPlace = PlaceModel(
          id: place.id,
          userId: place.userId,
          name: place.name,
          description: place.description,
          latitude: place.latitude,
          longitude: place.longitude,
          imageUrls: remoteUrls, // Update with remote URLs
          createdAt: place.createdAt,
          isSynced: true,
        );
        await _sqlite.update('places', syncedPlace.toMap(), place.id);
      }
      return right(unit);
    } catch (e) {
      return left(Failure.serverError(e.toString()));
    }
  }
}