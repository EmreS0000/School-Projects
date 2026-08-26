import '../../domain/entities/category.dart';

class CategoryModel extends Category {
  CategoryModel({
    super.id,
    required super.name,
    super.createdByUserId,
    super.isDefault,
    required super.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'created_by_user_id': createdByUserId,
      'is_default': isDefault ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory CategoryModel.fromMap(Map<String, dynamic> map) {
    return CategoryModel(
      id: map['id'] as int?,
      name: map['name'] as String,
      createdByUserId: map['created_by_user_id'] as int?,
      isDefault: (map['is_default'] as int) == 1,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Category toEntity() {
    return Category(
      id: id,
      name: name,
      createdByUserId: createdByUserId,
      isDefault: isDefault,
      createdAt: createdAt,
    );
  }
}
