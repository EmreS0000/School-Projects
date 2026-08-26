import '../../core/constants/app_constants.dart';
import '../database/database_helper.dart';
import '../models/rating_model.dart';
import '../../domain/entities/rating.dart';
import 'package:sqflite/sqflite.dart';

class RatingRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<List<Rating>> getRatingsForPlace(int placeId) async {
    final db = await _dbHelper.database;
    
    // Join with users table to get username
    final List<Map<String, dynamic>> maps = await db.rawQuery('''
      SELECT r.*, u.username as username
      FROM ${AppConstants.ratingsTable} r
      JOIN ${AppConstants.usersTable} u ON r.user_id = u.id
      WHERE r.place_id = ?
      ORDER BY r.created_at DESC
    ''', [placeId]);

    return List.generate(maps.length, (i) => RatingModel.fromMap(maps[i]).toEntity());
  }

  Future<int> upsertRating(Rating rating) async {
    final db = await _dbHelper.database;
    final ratingModel = RatingModel(
      id: rating.id,
      placeId: rating.placeId,
      userId: rating.userId,
      rating: rating.rating,
      comment: rating.comment,
      createdAt: rating.createdAt,
      updatedAt: rating.updatedAt,
    ).toMap();

    // Use INSERT OR REPLACE since we have UNIQUE(place_id, user_id)
    return await db.insert(
      AppConstants.ratingsTable,
      ratingModel,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> deleteRating(int id) async {
    final db = await _dbHelper.database;
    return await db.delete(
      AppConstants.ratingsTable,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<double> getAverageRating(int placeId) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> result = await db.rawQuery(
      'SELECT AVG(rating) as average FROM ${AppConstants.ratingsTable} WHERE place_id = ?',
      [placeId],
    );

    if (result.isNotEmpty && result.first['average'] != null) {
      return (result.first['average'] as num).toDouble();
    }
    return 0.0;
  }
}
