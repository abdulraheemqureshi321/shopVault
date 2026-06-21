class CategoryModel {
  final String id;
  final String name;
  final String image;
  final String icon;
  final String description;
  final int productCount;

  CategoryModel({
    required this.id,
    required this.name,
    this.image = '',
    this.icon = '',
    this.description = '',
    this.productCount = 0,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['_id'] ?? '',
      name: json['name'] ?? '',
      image: json['image'] ?? '',
      icon: json['icon'] ?? '',
      description: json['description'] ?? '',
      productCount: json['productCount'] ?? 0,
    );
  }
}
