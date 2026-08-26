import '../../data/repositories/place_repository.dart';

class DeletePlace {
  final PlaceRepository repository;

  DeletePlace(this.repository);

  Future<int> call(int id) async {
    return await repository.deletePlace(id);
  }
}


