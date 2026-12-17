class CategoryModel {
  final String id;
  final String name;
  final String description;
  final String imageUrl;
  final bool isActive;
  final int sortOrder;

  const CategoryModel({
    required this.id,
    required this.name,
    this.description = '',
    this.imageUrl = '',
    this.isActive = true,
    this.sortOrder = 0,
  });

  CategoryModel copyWith({
    String? id,
    String? name,
    String? description,
    String? imageUrl,
    bool? isActive,
    int? sortOrder,
  }) {
    return CategoryModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      isActive: isActive ?? this.isActive,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  // ── Serialization (Firestore-ready, used later) ──────────────────────────
  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'description': description,
        'imageUrl': imageUrl,
        'isActive': isActive,
        'sortOrder': sortOrder,
      };

  factory CategoryModel.fromMap(Map<String, dynamic> map) => CategoryModel(
        id: map['id'] as String,
        name: map['name'] as String,
        description: map['description'] as String? ?? '',
        imageUrl: map['imageUrl'] as String? ?? '',
        isActive: map['isActive'] as bool? ?? true,
        sortOrder: map['sortOrder'] as int? ?? 0,
      );

  @override
  String toString() => 'CategoryModel(id: $id, name: $name)';
}

// ─── Mock seed data ───────────────────────────────────────────────────────────

class MockCategories {
  MockCategories._();

  static List<CategoryModel> get all => [
        const CategoryModel(
          id: 'sisig_meals',
          name: 'Sisig Meals',
          description: 'Sisig rice combos with egg',
          sortOrder: 1,
        ),
        const CategoryModel(
          id: 'sisig_platters',
          name: 'Sisig Platters',
          description: 'Full platter servings of sisig',
          sortOrder: 2,
        ),
        const CategoryModel(
          id: 'side_dish',
          name: 'Side dish',
          description: 'Tasty sides and snacks',
          sortOrder: 3,
        ),
        const CategoryModel(
          id: 'soup_noodles',
          name: 'Soup/Noodles',
          description: 'Warm soups and noodle bowls',
          sortOrder: 4,
        ),
      ];
}
