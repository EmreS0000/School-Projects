import '../entities/place.dart';
import '../../data/repositories/place_repository.dart';

class GetAllPlaces {
  final PlaceRepository repository;

  GetAllPlaces(this.repository);

  Future<List<Place>> call() async {
    return await repository.getAllPlaces();
  }
}


