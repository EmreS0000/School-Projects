import '../../domain/entities/category.dart';
import '../../core/constants/app_constants.dart';
import '../database/database_helper.dart';
import '../models/category_model.dart';

class CategoryRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<List<Category>> getAllCategories() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      AppConstants.categoriesTable,
      orderBy: 'is_default DESC, name ASC',
    );

    return List.generate(maps.length, (i) {
      return CategoryModel.fromMap(maps[i]).toEntity();
    });
  }

  Future<int> insertCategory(Category category) async {
    final db = await _dbHelper.database;
    final model = CategoryModel(
      name: category.name,
      createdByUserId: category.createdByUserId,
      isDefault: category.isDefault,
      createdAt: category.createdAt,
    );
    return await db.insert(
      AppConstants.categoriesTable,
      model.toMap(),
    );
  }

  Future<Category?> getCategoryByName(String name) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      AppConstants.categoriesTable,
      where: 'name = ?',
      whereArgs: [name],
    );

    if (maps.isNotEmpty) {
      return CategoryModel.fromMap(maps.first).toEntity();
    }
    return null;
  }
}
