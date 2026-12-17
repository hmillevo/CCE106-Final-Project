class ProductModel {
  final String id;
  final String name;
  final String description;
  final double price;
  final String categoryId;
  final String imageUrl;
  final bool isAvailable;
  final DateTime? createdAt;

  const ProductModel({
    required this.id,
    required this.name,
    this.description = '',
    required this.price,
    required this.categoryId,
    this.imageUrl = '',
    this.isAvailable = true,
    this.createdAt,
  });

  ProductModel copyWith({
    String? id,
    String? name,
    String? description,
    double? price,
    String? categoryId,
    String? imageUrl,
    bool? isAvailable,
    DateTime? createdAt,
  }) {
    return ProductModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      categoryId: categoryId ?? this.categoryId,
      imageUrl: imageUrl ?? this.imageUrl,
      isAvailable: isAvailable ?? this.isAvailable,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  // ── Serialization ────────────────────────────────────────────────────────
  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'description': description,
        'price': price,
        'categoryId': categoryId,
        'imageUrl': imageUrl,
        'isAvailable': isAvailable,
        'createdAt': createdAt?.toIso8601String(),
      };

  factory ProductModel.fromMap(Map<String, dynamic> map) => ProductModel(
        id: map['id'] as String,
        name: map['name'] as String,
        description: map['description'] as String? ?? '',
        price: (map['price'] as num).toDouble(),
        categoryId: map['categoryId'] as String,
        imageUrl: map['imageUrl'] as String? ?? '',
        isAvailable: map['isAvailable'] as bool? ?? true,
        createdAt: map['createdAt'] != null
            ? DateTime.tryParse(map['createdAt'] as String)
            : null,
      );

  @override
  String toString() => 'ProductModel(id: $id, name: $name, price: $price)';
}

// ─── Mock seed data ───────────────────────────────────────────────────────────

class MockProducts {
  MockProducts._();

  static List<ProductModel> get all => [
        // ── Sisig Meals ───────────────────────────────────────────────────
        const ProductModel(
          id: 'prod_001',
          name: 'Pork Sisig and Rice with Egg',
          description:
              'Sizzling pork sisig served with steamed rice and a fried egg.',
          price: 85,
          categoryId: 'sisig_meals',
          imageUrl: 'https://res.cloudinary.com/gppu4elw/image/upload/v1795783174/nnt30u5tyjvaxcq2e2ke.png'

        ),
        const ProductModel(
          id: 'prod_002',
          name: 'Chicken Sisig and Rice with Egg',
          description:
              'Sizzling chicken sisig served with steamed rice and a fried egg.',
          price: 85,
          categoryId: 'sisig_meals',
          imageUrl:'https://res.cloudinary.com/gppu4elw/image/upload/v1795783174/kjcssez2e7dvnx7u1bb6.png'

        ),
        const ProductModel(
          id: 'prod_003',
          name: 'Pork Sisig and Rice with Double Egg',
          description:
              'Sizzling pork sisig served with steamed rice and two fried eggs.',
          price: 95,
          categoryId: 'sisig_meals',
          imageUrl:'https://res.cloudinary.com/gppu4elw/image/upload/v1795783173/oq8x8wjm81qdmtipqo3b.png'   
          
        ),
        const ProductModel(
          id: 'prod_004',
          name: 'Chicken Sisig and Rice with Double Egg',
          description:
              'Sizzling chicken sisig served with steamed rice and two fried eggs.',
          price: 95,
          categoryId: 'sisig_meals',
          imageUrl:'https://res.cloudinary.com/gppu4elw/image/upload/v1795783173/pviwapfs69l9peh8qyzx.png'
        ),

        // ── Sisig Platters ────────────────────────────────────────────────
        const ProductModel(
          id: 'prod_005',
          name: 'One Platter Pork Sisig',
          description:
              'A full platter of sizzling pork sisig, great for sharing.',
          price: 150,
          categoryId: 'sisig_platters',
          imageUrl:'https://res.cloudinary.com/gppu4elw/image/upload/v1795783173/avcu1ftundwwcu8qgzff.png'

        ),
        const ProductModel(
          id: 'prod_006',
          name: 'One Platter Chicken Sisig',
          description:
              'A full platter of sizzling chicken sisig, great for sharing.',
          price: 150,
          categoryId: 'sisig_platters',
          imageUrl:'https://res.cloudinary.com/gppu4elw/image/upload/v1795783173/fklfxy2oivjea8uc9xzh.png'
        ),

        // ── Side dish ─────────────────────────────────────────────────────
        const ProductModel(
          id: 'prod_007',
          name: 'Calamares',
          description:
              'Golden-fried squid rings seasoned to perfection.',
          price: 60,
          categoryId: 'side_dish',
          imageUrl:'https://res.cloudinary.com/gppu4elw/image/upload/v1795783173/o9x3hcqwgthwr1fvtnal.png'

        ),
        const ProductModel(
          id: 'prod_008',
          name: 'Lumpia',
          description:
              'Crispy Filipino spring rolls.',
          price: 10,
          categoryId: 'side_dish',
          imageUrl:'https://res.cloudinary.com/gppu4elw/image/upload/v1795783174/yyuim8ujsboeuystph5z.png'

        ),
        const ProductModel(
          id: 'prod_009',
          name: 'Japanese Siomai 3pcs',
          description:
              'Three pieces of Japanese-style steamed siomai.',
          price: 25,
          categoryId: 'side_dish',
          imageUrl:'https://res.cloudinary.com/gppu4elw/image/upload/v1795783174/puhwg6tzp7sc1ifebeml.png'

        ),
        const ProductModel(
          id: 'prod_010',
          name: 'Pork Siomai 3pcs',
          description:
              'Three pieces of classic pork siomai.',
          price: 20,
          categoryId: 'side_dish',
          imageUrl:'https://res.cloudinary.com/gppu4elw/image/upload/v1795783174/puhwg6tzp7sc1ifebeml.png'

        ),
        const ProductModel(
          id: 'prod_011',
          name: 'Chicken Siomai',
          description:
              'Steamed chicken siomai.',
          price: 20,
          categoryId: 'side_dish',
          imageUrl:'https://res.cloudinary.com/gppu4elw/image/upload/v1795783174/puhwg6tzp7sc1ifebeml.png'

        ),

        // ── Soup/Noodles ──────────────────────────────────────────────────
        const ProductModel(
          id: 'prod_012',
          name: 'Batchoy/Pork',
          description:
              'Hot pork batchoy noodle soup.',
          price: 60,
          categoryId: 'soup_noodles',
          imageUrl:'https://res.cloudinary.com/gppu4elw/image/upload/v1795783173/xwapwcmgngbrgzldgskb.png'

        ),
      ];
}
