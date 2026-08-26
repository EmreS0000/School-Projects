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

  List<Place> _places = []; // Fallback/General list
  List<Place> _publicPlaces = [];
  List<Place> _myPlaces = [];
  
  bool _isLoading = false;
  String? _error;

  String _lastLoadMode = 'all';
  int? _lastLoadUserId;
  String _selectedCategory = 'Tümü';

  String _searchQuery = '';

  List<Place> get places => _places;
  List<Place> get publicPlaces => _publicPlaces;
  List<Place> get myPlaces => _myPlaces;
  
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;

  List<Place> get filteredPublicPlaces {
    return _filterList(_publicPlaces.cast<Place>());
  }

  List<Place> get filteredMyPlaces {
    return _filterList(_myPlaces.cast<Place>());
  }

  List<Place> _filterList(List<Place> list) {
    if (_searchQuery.isEmpty) return list;
    final query = _searchQuery.toLowerCase();
    return list.where((place) {
      final titleMatch = place.title.toLowerCase().contains(query);
      final categoryMatch = place.category.toLowerCase().contains(query);
      return titleMatch || categoryMatch;
    }).toList();
  }

  // Keep for backward compatibility if any screen still uses filteredPlaces
  @Deprecated('Use filteredPublicPlaces or filteredMyPlaces')
  List<Place> get filteredPlaces {
    if (_lastLoadMode == 'public') return filteredPublicPlaces;
    if (_lastLoadMode == 'my') return filteredMyPlaces;
    return _filterList(_places);
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  void clearSearch() {
    if (_searchQuery.isEmpty) return;
    _searchQuery = '';
    notifyListeners();
  }

  Future<void> loadPlaces() async {
    _lastLoadMode = 'all';
    _lastLoadUserId = null;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _places = await _getAllPlaces();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setSelectedCategory(String category) {
    if (_selectedCategory == category) return;
    _selectedCategory = category;
    notifyListeners();
    
    // If we are on public places (Map), reload with new filter
    if (_lastLoadMode == 'public') {
      loadPublicPlaces(category: category, userId: _lastLoadUserId);
    }
  }

  Future<void> loadMyPlaces(int userId) async {
    _lastLoadMode = 'my';
    _lastLoadUserId = userId;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _myPlaces = await _getMyPlaces(userId);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadPublicPlaces({String? category, int? userId}) async {
    _lastLoadMode = 'public';
    _lastLoadUserId = userId;
    
    // If category is provided, update state. If not, use current state.
    if (category != null) {
      _selectedCategory = category;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _publicPlaces = await _getPublicPlaces(category: _selectedCategory, userId: userId);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _refreshAllLists() async {
    final userId = _lastLoadUserId;
    if (userId != null) {
      try {
        final results = await Future.wait([
          _getMyPlaces(userId),
          _getPublicPlaces(category: _selectedCategory, userId: userId),
        ]);
        
        _myPlaces = results[0];
        _publicPlaces = results[1];
        notifyListeners();
      } catch (e) {
        _error = e.toString();
        notifyListeners();
      }
    } else {
      await loadPlaces();
    }
  }

  Future<bool> addPlace(Place place) async {
    try {
      final id = await _addPlace(place);
      final newPlace = place.copyWith(id: id);
      _addToInternalLists(newPlace);
      notifyListeners();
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
      // For update, we can still use the local update method or refresh
      updatePlaceLocally(place);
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
      _removeFromInternalLists(id);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> addToMyPlaces(Place place, int userId) async {
    try {
      final newPlace = place.copyWith(
        id: null,
        userId: userId,
        ownerUserId: userId,
        isPublic: false,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      
      // Duplicate Check: Check if we already have a place with same location/title in _myPlaces
      final isDuplicate = _myPlaces.any((p) => 
        (p.latitude == place.latitude && p.longitude == place.longitude) ||
        (p.title == place.title && p.description == place.description)
      );

      if (isDuplicate) {
        throw Exception('Bu mekan zaten kayıtlı!');
      }

      final id = await _addPlace(newPlace);
      final savedPlace = newPlace.copyWith(id: id);
      _addToInternalLists(savedPlace);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  void _addToInternalLists(Place place) {
    _places.add(place);
    
    // Check if it belongs to 'My Places' based on current context
    if (_lastLoadUserId != null && place.ownerUserId == _lastLoadUserId) {
      _myPlaces.insert(0, place);
    }

    // Check if it belongs to 'Public Places' (Map)
    // Map shows public items + my items
    if (place.isPublic || (_lastLoadUserId != null && place.ownerUserId == _lastLoadUserId)) {
      _publicPlaces.add(place);
    }
  }

  void _removeFromInternalLists(int id) {
    _places.removeWhere((p) => p.id == id);
    _myPlaces.removeWhere((p) => p.id == id);
    _publicPlaces.removeWhere((p) => p.id == id);
  }

  Future<void> toggleFavorite(Place place) async {
    try {
      final updatedPlace = place.copyWith(
        isFavorite: !place.isFavorite,
        updatedAt: DateTime.now(),
      );

      // Update in DB
      await _updatePlace(updatedPlace);

      // Update Locally
      updatePlaceLocally(updatedPlace);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  // Stats for Profile
  int get totalMyPlacesCount => _myPlaces.length;
  int get favoriteMyPlacesCount => _myPlaces.where((p) => p.isFavorite).length;

  /// Updates a place in the local lists and notifies listeners for real-time UI updates.
  void updatePlaceLocally(Place updatedPlace) {
    // Update public list
    final pubIndex = _publicPlaces.indexWhere((p) => p.id == updatedPlace.id);
    if (pubIndex != -1) {
      _publicPlaces[pubIndex] = updatedPlace;
    }
    
    // Update my list
    final myIndex = _myPlaces.indexWhere((p) => p.id == updatedPlace.id);
    if (myIndex != -1) {
      _myPlaces[myIndex] = updatedPlace;
    }

    notifyListeners();
  }
}
