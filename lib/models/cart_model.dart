import 'product_model.dart';

class CartItemModel {
  final String id;
  final ProductModel product;
  int quantity;
  final String size;
  final String color;
  final double subtotal;

  CartItemModel({
    required this.id,
    required this.product,
    this.quantity = 1,
    this.size = '',
    this.color = '',
    this.subtotal = 0,
  });

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    return CartItemModel(
      id: json['id'] ?? json['_id'] ?? '',
      product: ProductModel.fromJson(json['product']),
      quantity: json['quantity'] ?? 1,
      size: json['size'] ?? '',
      color: json['color'] ?? '',
      subtotal: (json['subtotal'] ?? 0).toDouble(),
    );
  }

  double get itemTotal => product.effectivePrice * quantity;
}
