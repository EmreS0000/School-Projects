import 'package:fpdart/fpdart.dart';
import 'failures.dart';
import 'place.dart';
import 'dart:io';

abstract class IPlaceRepository {
  Future<Either<Failure, List<Place>>> getPlaces();
  Future<Either<Failure, Unit>> addPlace(Place place, List<File> images);
  Future<Either<Failure, Unit>> syncPlaces();
}