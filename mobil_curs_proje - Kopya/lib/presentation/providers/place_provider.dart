import 'package:flutter/foundation.dart';
import '../../domain/entities/place.dart';
import '../../data/repositories/place_repository.dart';
import '../../domain/usecases/get_all_places.dart';
import '../../domain/usecases/add_place.dart';
import '../../domain/usecases/update_place.dart';
import '../../domain/usecases/delete_place.dart';

class PlaceProvider extends ChangeNotifier {
  final GetAllPlaces _getAllPlaces = GetAllPlaces(PlaceRepository());
  final AddPlace _addPlace = AddPlace(PlaceRepository());
  final UpdatePlace _updatePlace = UpdatePlace(PlaceRepository());
  final DeletePlace _deletePlace = DeletePlace(PlaceRepository());

  List<Place> _places = [];
  bool _isLoading = false;
  String? _error;

  List<Place> get places => _places;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadPlaces() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _places = await _getAllPlaces();
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addPlace(Place place) async {
    try {
      await _addPlace(place);
      await loadPlaces();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updatePlace(Place place) async {
    try {
      await _updatePlace(place);
      await loadPlaces();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deletePlace(int id) async {
    try {
      await _deletePlace(id);
      await loadPlaces();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }
}


