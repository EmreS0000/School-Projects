import '../../data/repositories/place_repository.dart';
import '../entities/place.dart';

class GetPublicPlaces {
  final PlaceRepository repository;

  GetPublicPlaces(this.repository);

  Future<List<Place>> call({String? category, int? userId}) async {
    return await repository.getPublicPlaces(category: category, userId: userId);
  }
}
