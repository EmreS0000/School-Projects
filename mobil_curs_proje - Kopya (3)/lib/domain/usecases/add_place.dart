import '../entities/place.dart';
import '../../data/repositories/place_repository.dart';

class AddPlace {
  final PlaceRepository repository;

  AddPlace(this.repository);

  Future<int> call(Place place) async {
    return await repository.insertPlace(place);
  }
}


