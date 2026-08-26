import 'package:flutter/foundation.dart';
import '../../domain/entities/rating.dart';
import '../../data/repositories/rating_repository.dart';
import '../../data/repositories/place_repository.dart';

class RatingProvider extends ChangeNotifier {
  final RatingRepository _repository = RatingRepository();
  final PlaceRepository _placeRepository = PlaceRepository();

  List<Rating> _ratings = [];
  bool _isLoading = false;
  String? _error;

  List<Rating> get ratings => _ratings;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadRatingsForPlace(int placeId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _ratings = await _repository.getRatingsForPlace(placeId);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<double?> submitRating(Rating rating, int currentUserId) async {
    if (rating.userId != currentUserId) {
      _error = "Unauthorized to submit rating for another user.";
      notifyListeners();
      return null;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _repository.upsertRating(rating);
      await loadRatingsForPlace(rating.placeId);
      
      final avg = await _repository.getAverageRating(rating.placeId);
      final place = await _placeRepository.getPlaceById(rating.placeId);
      if (place != null) {
        await _placeRepository.updatePlace(place.copyWith(rating: avg));
      }
      
      return avg;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<double?> deleteRating(int ratingId, int placeId, int currentUserId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final ratings = await _repository.getRatingsForPlace(placeId);
      final ratingToDelete = ratings.firstWhere((r) => r.id == ratingId);
      
      if (ratingToDelete.userId != currentUserId) {
         _error = "Unauthorized to delete this rating.";
         _isLoading = false;
         notifyListeners();
         return null;
      }

      await _repository.deleteRating(ratingId);
      await loadRatingsForPlace(placeId);
      
      final avg = await _repository.getAverageRating(placeId);
      final place = await _placeRepository.getPlaceById(placeId);
      if (place != null) {
        await _placeRepository.updatePlace(place.copyWith(rating: avg));
      }
      
      return avg;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
