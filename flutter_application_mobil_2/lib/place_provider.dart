import 'dart:async';
import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:uuid/uuid.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'injection.dart';
import 'place.dart';
import 'i_place_repository.dart';

part 'place_provider.g.dart';

@riverpod
class PlaceList extends _$PlaceList {
  late final IPlaceRepository _repository;

  @override
  FutureOr<List<Place>> build() async {
    _repository = getIt<IPlaceRepository>();
    return _fetchPlaces();
  }

  Future<List<Place>> _fetchPlaces() async {
    final result = await _repository.getPlaces();
    return result.fold(
      (failure) => throw Exception(failure.toString()),
      (places) => places,
    );
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _fetchPlaces());
  }

  Future<void> addPlace({
    required String name,
    required String description,
    required double latitude,
    required double longitude,
    required List<File> images,
  }) async {
    state = const AsyncValue.loading();

    final user = FirebaseAuth.instance.currentUser;

    final place = Place(
      id: const Uuid().v4(),
      userId: user?.uid ?? 'anonymous',
      name: name,
      description: description,
      latitude: latitude,
      longitude: longitude,
      imageUrls: [], // Repository will handle local paths
      createdAt: DateTime.now(),
    );

    final result = await _repository.addPlace(place, images);

    // Refresh the list to show the new item
    await refresh();
  }
}