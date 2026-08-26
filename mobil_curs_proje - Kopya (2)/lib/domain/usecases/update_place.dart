import '../entities/place.dart';
import '../../data/repositories/place_repository.dart';

class UpdatePlace {
  final PlaceRepository repository;

  UpdatePlace(this.repository);

  Future<int> call(Place place) async {
    return await repository.updatePlace(place);
  }
}


