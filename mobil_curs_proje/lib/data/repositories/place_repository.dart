import '../../domain/entities/place.dart';
import '../../core/constants/app_constants.dart';
import '../database/database_helper.dart';
import '../models/place_model.dart';

class PlaceRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<List<Place>> getAllPlaces() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      AppConstants.placesTable,
      orderBy: 'created_at DESC',
    );

    return List.generate(maps.length, (i) {
      return PlaceModel.fromMap(maps[i]).toEntity();
    });
  }

  Future<List<Place>> getMyPlaces(int userId) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      AppConstants.placesTable,
      where: 'owner_user_id = ?',
      whereArgs: [userId],
      orderBy: 'created_at DESC',
    );

    return List.generate(maps.length, (i) => PlaceModel.fromMap(maps[i]).toEntity());
  }

  Future<List<Place>> getPublicPlaces({String? category, int? userId}) async {
    final db = await _dbHelper.database;
    
    // Rule: Show public + own
    String whereClause = '(is_public = ?';
    List<dynamic> whereArgs = [1];
    
    if (userId != null) {
      whereClause += ' OR owner_user_id = ?';
      whereArgs.add(userId);
    }
    whereClause += ')';
    
    if (category != null && category != 'Tümü') {
      whereClause += ' AND category = ?';
      whereArgs.add(category);
    }

    final List<Map<String, dynamic>> maps = await db.query(
      AppConstants.placesTable,
      where: whereClause,
      whereArgs: whereArgs,
      orderBy: 'created_at DESC',
    );

    return List.generate(maps.length, (i) => PlaceModel.fromMap(maps[i]).toEntity());
  }

  Future<Place?> getPlaceById(int id) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      AppConstants.placesTable,
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return PlaceModel.fromMap(maps.first).toEntity();
    }
    return null;
  }

  Future<int> insertPlace(Place place) async {
    final db = await _dbHelper.database;
    final placeModel = PlaceModel(
      userId: place.userId!,
      ownerUserId: place.ownerUserId ?? place.userId!,
      title: place.title,
      description: place.description,
      latitude: place.latitude,
      longitude: place.longitude,
      imagePath: place.imagePath,
      category: place.category,
      isPublic: place.isPublic,
      isFavorite: place.isFavorite,
      rating: place.rating,
      createdAt: place.createdAt,
      updatedAt: place.updatedAt,
    );
    return await db.insert(
      AppConstants.placesTable,
      placeModel.toMap(),
    );
  }

  Future<int> updatePlace(Place place) async {
    final db = await _dbHelper.database;
    final placeModel = PlaceModel(
      id: place.id,
      userId: place.userId!,
      ownerUserId: place.ownerUserId ?? place.userId!,
      title: place.title,
      description: place.description,
      latitude: place.latitude,
      longitude: place.longitude,
      imagePath: place.imagePath,
      category: place.category,
      isPublic: place.isPublic,
      isFavorite: place.isFavorite,
      rating: place.rating,
      createdAt: place.createdAt,
      updatedAt: place.updatedAt,
    );
    return await db.update(
      AppConstants.placesTable,
      placeModel.toMap(),
      where: 'id = ?',
      whereArgs: [place.id],
    );
  }

  Future<int> deletePlace(int id) async {
    final db = await _dbHelper.database;
    return await db.delete(
      AppConstants.placesTable,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}


