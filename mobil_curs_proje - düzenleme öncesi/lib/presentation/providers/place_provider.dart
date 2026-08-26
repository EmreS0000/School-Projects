import 'package:flutter/foundation.dart';
import '../../domain/entities/place.dart';
import '../../data/repositories/place_repository.dart';
import '../../domain/usecases/get_all_places.dart';
import '../../domain/usecases/get_my_places.dart';
import '../../domain/usecases/get_public_places.dart';
import '../../domain/usecases/add_place.dart';
import '../../domain/usecases/update_place.dart';
import '../../domain/usecases/delete_place.dart';

class PlaceProvider extends ChangeNotifier {
  final GetAllPlaces _getAllPlaces = GetAllPlaces(PlaceRepository());
  final GetMyPlaces _getMyPlaces = GetMyPlaces(PlaceRepository());
  final GetPublicPlaces _getPublicPlaces = GetPublicPlaces(PlaceRepository());
  final AddPlace _addPlace = AddPlace(PlaceRepository());
  final UpdatePlace _updatePlace = UpdatePlace(PlaceRepository());
  final DeletePlace _deletePlace = DeletePlace(PlaceRepository());

  List<Place> _places = [];
  bool _isLoading = false;
  String? _error;

  // Track last load mode so refresh after mutations keeps same view
  String _lastLoadMode = 'all'; // 'all' | 'my' | 'public'
  int? _lastLoadUserId;

  List<Place> get places => _places;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadPlaces() async {
    _lastLoadMode = 'all';
    _lastLoadUserId = null;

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

  Future<void> loadMyPlaces(int userId) async {
    _lastLoadMode = 'my';
    _lastLoadUserId = userId;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _places = await _getMyPlaces(userId);
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadPublicPlaces() async {
    _lastLoadMode = 'public';
    _lastLoadUserId = null;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _places = await _getPublicPlaces();
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _reloadLast() async {
    if (_lastLoadMode == 'my' && _lastLoadUserId != null) {
      await loadMyPlaces(_lastLoadUserId!);
    } else if (_lastLoadMode == 'public') {
      await loadPublicPlaces();
    } else {
      await loadPlaces();
    }
  }

  Future<bool> addPlace(Place place) async {
    try {
      await _addPlace(place);
      await _reloadLast();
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
      await _reloadLast();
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
      await _reloadLast();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }
}


