import 'package:flutter/material.dart';
import '../models/cart_model.dart';
import '../services/api_service.dart';
import '../config/constants.dart';

class CartProvider extends ChangeNotifier {
  final ApiService _api = ApiService();

  List<CartItemModel> _items = [];
  bool _isLoading = false;
  double _total = 0;

  List<CartItemModel> get items => _items;
  bool get isLoading => _isLoading;
  double get total => _total;
  int get itemCount => _items.length;
  bool get isEmpty => _items.isEmpty;
  double get shippingPrice => _total > 5000 ? 0 : 250;
  double get taxPrice => (_total * 0.05).roundToDouble();
  double get grandTotal => _total + shippingPrice + taxPrice;

  Future<void> fetchCart() async {
    _isLoading = true;
    notifyListeners();

    final result = await _api.get(ApiConstants.cart, auth: true);
    _isLoading = false;
    if (result['success'] == true) {
      final data = result['data'];
      _items = (data['items'] as List).map((i) => CartItemModel.fromJson(i)).toList();
      _total = (data['total'] ?? 0).toDouble();
    }
    notifyListeners();
  }

  Future<bool> addToCart(String productId, {int quantity = 1, String size = '', String color = ''}) async {
    final result = await _api.post(ApiConstants.cart, auth: true, body: {
      'productId': productId,
      'quantity': quantity,
      'size': size,
      'color': color,
    });

    if (result['success'] == true) {
      await fetchCart();
      return true;
    }
    return false;
  }

  Future<void> updateQuantity(String itemId, int quantity) async {
    if (quantity < 1) return;
    // Optimistic update
    final index = _items.indexWhere((i) => i.id == itemId);
    if (index != -1) {
      _items[index].quantity = quantity;
      _recalcTotal();
      notifyListeners();
    }

    await _api.put(ApiConstants.cartItem(itemId), auth: true, body: {'quantity': quantity});
  }

  Future<void> removeItem(String itemId) async {
    _items.removeWhere((i) => i.id == itemId);
    _recalcTotal();
    notifyListeners();

    await _api.delete(ApiConstants.cartItem(itemId), auth: true);
  }

  Future<void> clearCart() async {
    _items = [];
    _total = 0;
    notifyListeners();

    await _api.delete(ApiConstants.clearCart, auth: true);
  }

  void _recalcTotal() {
    _total = _items.fold(0, (sum, item) => sum + item.itemTotal);
  }

  void resetCart() {
    _items = [];
    _total = 0;
    notifyListeners();
  }
}
