class ProductModel {
  final String id;
  final String name;
  final String description;
  final double price;
  final double discountPrice;
  final List<String> images;
  final CategoryInfo? category;
  final String brand;
  final int stock;
  final List<String> sizes;
  final List<ColorOption> colors;
  final double ratings;
  final int numReviews;
  final bool isFeatured;
  final List<String> tags;

  ProductModel({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    this.discountPrice = 0,
    this.images = const [],
    this.category,
    this.brand = '',
    this.stock = 0,
    this.sizes = const [],
    this.colors = const [],
    this.ratings = 0,
    this.numReviews = 0,
    this.isFeatured = false,
    this.tags = const [],
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['_id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      discountPrice: (json['discountPrice'] ?? 0).toDouble(),
      images: json['images'] != null ? List<String>.from(json['images']) : [],
      category: json['category'] != null
          ? (json['category'] is String
              ? CategoryInfo(id: json['category'], name: '')
              : CategoryInfo.fromJson(json['category']))
          : null,
      brand: json['brand'] ?? '',
      stock: json['stock'] ?? 0,
      sizes: json['sizes'] != null ? List<String>.from(json['sizes']) : [],
      colors: json['colors'] != null
          ? (json['colors'] as List).map((c) => ColorOption.fromJson(c)).toList()
          : [],
      ratings: (json['ratings'] ?? 0).toDouble(),
      numReviews: json['numReviews'] ?? 0,
      isFeatured: json['isFeatured'] ?? false,
      tags: json['tags'] != null ? List<String>.from(json['tags']) : [],
    );
  }

  double get effectivePrice => discountPrice > 0 ? discountPrice : price;
  bool get hasDiscount => discountPrice > 0 && discountPrice < price;
  int get discountPercent => hasDiscount ? (((price - discountPrice) / price) * 100).round() : 0;
  bool get inStock => stock > 0;
  String get mainImage => images.isNotEmpty ? images[0] : '';
}

class ColorOption {
  final String name;
  final String hex;

  ColorOption({required this.name, required this.hex});

  factory ColorOption.fromJson(Map<String, dynamic> json) {
    return ColorOption(name: json['name'] ?? '', hex: json['hex'] ?? '#000000');
  }
}

class CategoryInfo {
  final String id;
  final String name;

  CategoryInfo({required this.id, required this.name});

  factory CategoryInfo.fromJson(Map<String, dynamic> json) {
    return CategoryInfo(id: json['_id'] ?? '', name: json['name'] ?? '');
  }
}
