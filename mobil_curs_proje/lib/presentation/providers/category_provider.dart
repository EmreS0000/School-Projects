import '../../domain/entities/category.dart';
import '../../data/repositories/category_repository.dart';
import 'package:flutter/material.dart';


class CategoryProvider extends ChangeNotifier {
  final CategoryRepository _repository = CategoryRepository();

  List<Category> _categories = [];
  bool _isLoading = false;
  String? _error;

  List<Category> get categories => _categories;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadCategories() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _categories = await _repository.getAllCategories();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Category?> addCategory(String name, int? userId) async {
    try {
      // Check if already exists
      final existing = await _repository.getCategoryByName(name);
      if (existing != null) return existing;

      final category = Category(
        name: name,
        createdByUserId: userId,
        isDefault: false,
        createdAt: DateTime.now(),
      );

      final id = await _repository.insertCategory(category);
      final newCategory = category.copyWith(id: id);
      
      await loadCategories(); // Refresh list
      return newCategory;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }
}
