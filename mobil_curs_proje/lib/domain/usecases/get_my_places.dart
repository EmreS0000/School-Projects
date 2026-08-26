import '../../data/repositories/place_repository.dart';
import '../entities/place.dart';

class GetMyPlaces {
  final PlaceRepository repository;

  GetMyPlaces(this.repository);

  Future<List<Place>> call(int userId) async {
    return await repository.getMyPlaces(userId);
  }
}
