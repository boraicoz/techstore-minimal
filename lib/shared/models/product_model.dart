import 'package:hive/hive.dart';

part 'product_model.g.dart';

@HiveType(typeId: 0)
class Product extends HiveObject {
  @HiveField(0)
  final int id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String description;

  @HiveField(3)
  final double price;

  @HiveField(4)
  final double rating;

  @HiveField(5)
  final String thumbnail;

  @HiveField(6)
  final List<String> images;

  @HiveField(7)
  final String category;

  @HiveField(8)
  final String brand;

  @HiveField(9)
  final int stock;

  @HiveField(10)
  final double discountPercentage;

  @HiveField(11)
  final String? sku;

  @HiveField(12)
  final double? weight;

  @HiveField(13)
  final List<String> tags;

  Product({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.rating,
    required this.thumbnail,
    required this.images,
    required this.category,
    required this.brand,
    required this.stock,
    required this.discountPercentage,
    this.sku,
    this.weight,
    this.tags = const [],
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      rating: (json['rating'] ?? 0).toDouble(),
      thumbnail: json['thumbnail'] ?? '',
      images: List<String>.from(json['images'] ?? []),
      category: json['category'] ?? '',
      brand: json['brand'] ?? 'Unknown',
      stock: json['stock'] ?? 0,
      discountPercentage: (json['discountPercentage'] ?? 0).toDouble(),
      sku: json['sku'],
      weight: json['weight']?.toDouble(),
      tags: List<String>.from(json['tags'] ?? []),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'price': price,
        'rating': rating,
        'thumbnail': thumbnail,
        'images': images,
        'category': category,
        'brand': brand,
        'stock': stock,
        'discountPercentage': discountPercentage,
        'sku': sku,
        'weight': weight,
        'tags': tags,
      };

  double get discountedPrice =>
      discountPercentage > 0 ? price * (1 - discountPercentage / 100) : price;

  double get savedAmount => price - discountedPrice;
  bool get hasDiscount => discountPercentage > 0;
  bool get inStock => stock > 0;
  bool get lowStock => stock > 0 && stock <= 5;

  Product copyWith({
    int? id,
    String? title,
    String? description,
    double? price,
    double? rating,
    String? thumbnail,
    List<String>? images,
    String? category,
    String? brand,
    int? stock,
    double? discountPercentage,
  }) {
    return Product(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      price: price ?? this.price,
      rating: rating ?? this.rating,
      thumbnail: thumbnail ?? this.thumbnail,
      images: images ?? this.images,
      category: category ?? this.category,
      brand: brand ?? this.brand,
      stock: stock ?? this.stock,
      discountPercentage: discountPercentage ?? this.discountPercentage,
      sku: sku,
      weight: weight,
      tags: tags,
    );
  }
}

@HiveType(typeId: 1)
class CartItem extends HiveObject {
  @HiveField(0)
  final Product product;

  @HiveField(1)
  int quantity;

  CartItem({required this.product, this.quantity = 1});

  double get totalPrice => product.discountedPrice * quantity;
}

// ── Filter Model ───────────────────────────────────────────────────────────────
class ProductFilter {
  final String query;
  final String category;
  final double minPrice;
  final double maxPrice;
  final double minRating;
  final bool inStockOnly;
  final SortOption sortOption;

  const ProductFilter({
    this.query = '',
    this.category = 'All',
    this.minPrice = 0,
    this.maxPrice = 2000,
    this.minRating = 0,
    this.inStockOnly = false,
    this.sortOption = SortOption.relevance,
  });

  ProductFilter copyWith({
    String? query,
    String? category,
    double? minPrice,
    double? maxPrice,
    double? minRating,
    bool? inStockOnly,
    SortOption? sortOption,
  }) {
    return ProductFilter(
      query: query ?? this.query,
      category: category ?? this.category,
      minPrice: minPrice ?? this.minPrice,
      maxPrice: maxPrice ?? this.maxPrice,
      minRating: minRating ?? this.minRating,
      inStockOnly: inStockOnly ?? this.inStockOnly,
      sortOption: sortOption ?? this.sortOption,
    );
  }

  bool get hasActiveFilters =>
      category != 'All' ||
      minPrice > 0 ||
      maxPrice < 2000 ||
      minRating > 0 ||
      inStockOnly ||
      sortOption != SortOption.relevance;
}

enum SortOption {
  relevance('Varsayılan'),
  priceLow('Fiyat: Düşük → Yüksek'),
  priceHigh('Fiyat: Yüksek → Düşük'),
  ratingHigh('En Yüksek Puan'),
  newest('En Yeni'),
  discount('En Yüksek İndirim');

  final String label;
  const SortOption(this.label);
}
