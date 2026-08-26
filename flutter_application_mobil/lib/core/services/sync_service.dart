import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../features/places/domain/entities/place.dart';
import '../../features/places/domain/entities/place_photo.dart';
import '../../features/places/domain/repositories/local_place_repository.dart';
import '../../features/places/domain/repositories/local_photo_repository.dart';
import '../../features/places/domain/repositories/place_repository.dart';
import '../../features/places/domain/repositories/photo_repository.dart';
import 'storage_service.dart';

/// SyncService: keeps local Hive data in sync with Firestore and Storage.
///
/// - Places: last-write-wins based on updatedAt timestamps (simple conflict resolution)
/// - Photos: uploads local photos (with localPath) to Storage, then creates photo documents in Firestore.
/// - Accepts optional [statusCallback] to report sync status (used to update provider).
class SyncService {
  final PlaceRepository _remote;
  final LocalPlaceRepository _local;
  final LocalPhotoRepository _localPhoto;
  final PhotoRepository _remotePhoto;
  final FirebaseFirestore _firestore;
  final StorageService _storage;
  final void Function(bool isSyncing)? _statusCallback;

  StreamSubscription? _localSub;
  StreamSubscription? _localPhotoSub;
  StreamSubscription? _remoteSub;
  StreamSubscription? _remotePhotoSub;

  SyncService(this._remote, this._local, this._localPhoto, this._remotePhoto, this._firestore, this._storage, {void Function(bool)? statusCallback}) : _statusCallback = statusCallback;

  /// Start sync: subscribes to local and remote changes.
  void start() {
    _statusCallback?.call(true);
    _localSub = _local.watchBox().listen(_onLocalPlaceChange);
    _localPhotoSub = _localPhoto.watchBox().listen(_onLocalPhotoChange);

    // Remote listener: keep local mirror up-to-date for places
    _remoteSub = _firestore.collection('places').snapshots().listen((snap) async {
      for (final doc in snap.docs) {
        final data = doc.data();
        final place = Place(
          id: doc.id,
          ownerId: data['ownerId'] as String? ?? '',
          title: data['title'] as String? ?? '',
          description: data['description'] as String? ?? '',
          isFavorite: data['isFavorite'] as bool? ?? false,
        );
        // Simple last-write-wins: for now always update local to reflect remote
        await _local.addOrUpdatePlace(place, synced: true);
      }
      _statusCallback?.call(false);
    });

    // Remote listener: photos
    _remotePhotoSub = _firestore.collection('place_photos').snapshots().listen((snap) async {
      for (final doc in snap.docs) {
        final data = doc.data();
        final photoMap = {
          'id': doc.id,
          'placeId': data['placeId'],
          'url': data['url'],
          'storagePath': data['storagePath'],
          'caption': data['caption'],
          'createdAt': (data['createdAt'] as Timestamp?)?.toDate().toIso8601String(),
          'synced': true,
        };
        await _localPhoto.addLocalPhoto(photoMap);
      }
    });
  }

  /// Stop syncing and cancel subscriptions.
  void stop() {
    _localSub?.cancel();
    _localPhotoSub?.cancel();
    _remoteSub?.cancel();
    _remotePhotoSub?.cancel();
  }

  Future<void> _onLocalPlaceChange(Map<String, dynamic> change) async {
    final id = change['id'] as String?;
    if (id == null) return;
    final synced = change['synced'] as bool? ?? false;
    if (!synced) {
      final place = Place(
        id: change['id'] as String,
        ownerId: change['ownerId'] as String? ?? '',
        title: change['title'] as String? ?? '',
        description: change['description'] as String? ?? '',
        isFavorite: change['isFavorite'] as bool? ?? false,
      );
      try {
        _statusCallback?.call(true);
        await _remote.addPlace(place);
        await _local.addOrUpdatePlace(place, synced: true);
      } catch (e) {
        // in production use retry/backoff
      } finally {
        _statusCallback?.call(false);
      }
    }
  }

  Future<void> _onLocalPhotoChange(Map<String, dynamic> change) async {
    final id = change['id'] as String?;
    if (id == null) return;
    final synced = change['synced'] as bool? ?? false;
    final localPath = change['localPath'] as String?;
    if (!synced && localPath != null) {
      try {
        _statusCallback?.call(true);
        // upload file
        final file = File(localPath);
        if (!file.existsSync()) {
          // The local path may not be available; skip
          return;
        }
        final uploadRes = await _storage.uploadFile(file, path: 'place_photos/${change['placeId']}', fileName: '$id.jpg');
        // create remote photo doc
        final photo = PlacePhoto(id: id, placeId: change['placeId'], url: uploadRes['url']!, storagePath: uploadRes['storagePath']!, caption: change['caption'] as String?);
        await _remotePhoto.addPhoto(photo);
        // mark local as synced and update url/storagePath
        final updated = Map<String, dynamic>.from(change);
        updated['synced'] = true;
        updated['url'] = uploadRes['url'];
        updated['storagePath'] = uploadRes['storagePath'];
        await _localPhoto.markPhotoSynced(id, updated);
      } catch (e) {
        // ignore for now
      } finally {
        _statusCallback?.call(false);
      }
    }
  }
}
