import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_application_mobil/core/services/storage_service.dart';
import '../../data/repositories/firestore_place_repository.dart';
import '../../data/repositories/firestore_photo_repository.dart';
import '../../data/repositories/hive_place_repository.dart';
import '../../data/repositories/hive_photo_repository.dart';
import 'package:flutter_application_mobil/core/state/sync_status.dart';
import 'package:flutter_application_mobil/core/services/sync_service.dart';
import '../../domain/entities/place.dart';

final firebaseFirestoreProvider = Provider((ref) => FirebaseFirestore.instance);
final firebaseStorageProvider = Provider((ref) => FirebaseStorage.instance);

final placeRepositoryProvider = Provider((ref) => FirestorePlaceRepository(ref.read(firebaseFirestoreProvider)));
final photoRepositoryProvider = Provider((ref) => FirestorePhotoRepository(ref.read(firebaseFirestoreProvider)));
final storageServiceProvider = Provider((ref) => StorageService(ref.read(firebaseStorageProvider)));

final hivePlaceRepositoryProvider = Provider((ref) => HivePlaceRepository());
final hivePhotoRepositoryProvider = Provider((ref) => HivePhotoRepository());

final placesStreamProvider = StreamProvider<List<Place>>((ref) {
  final repo = ref.read(placeRepositoryProvider);
  return repo.watchPlaces();
});

// Sync service provider: creates and starts SyncService when read.
final syncServiceProvider = Provider((ref) {
  // read sync status setter
  void setStatus(bool isSyncing) {
    final notifier = ref.read(syncStatusProvider.notifier);
    if (isSyncing) {
      notifier.setSyncing();
    } else {
      notifier.setIdle();
    }
  }

  final sync = SyncService(
    ref.read(placeRepositoryProvider),
    ref.read(hivePlaceRepositoryProvider),
    ref.read(hivePhotoRepositoryProvider),
    ref.read(photoRepositoryProvider),
    ref.read(firebaseFirestoreProvider),
    ref.read(storageServiceProvider),
    statusCallback: setStatus,
  );
  sync.start();
  ref.onDispose(() => sync.stop());
  return sync;
});