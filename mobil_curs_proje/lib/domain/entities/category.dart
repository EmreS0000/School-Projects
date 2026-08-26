class Category {
  final int? id;
  final String name;
  final int? createdByUserId;
  final bool isDefault;
  final DateTime createdAt;

  Category({
    this.id,
    required this.name,
    this.createdByUserId,
    this.isDefault = false,
    required this.createdAt,
  });

  Category copyWith({
    int? id,
    String? name,
    int? createdByUserId,
    bool? isDefault,
    DateTime? createdAt,
  }) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      createdByUserId: createdByUserId ?? this.createdByUserId,
      isDefault: isDefault ?? this.isDefault,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
