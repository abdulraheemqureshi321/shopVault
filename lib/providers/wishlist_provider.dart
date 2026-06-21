import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../services/api_service.dart';
import '../config/constants.dart';

class WishlistProvider extends ChangeNotifier {
  final ApiService _api = ApiService();

  List<ProductModel> _items = [];
  final Set<String> _wishlistIds = {};
  bool _isLoading = false;

  List<ProductModel> get items => _items;
  bool get isLoading => _isLoading;
  int get itemCount => _items.length;

  bool isInWishlist(String productId) => _wishlistIds.contains(productId);

  Future<void> fetchWishlist() async {
    _isLoading = true;
    notifyListeners();

    final result = await _api.get(ApiConstants.wishlist, auth: true);
    _isLoading = false;
    if (result['success'] == true) {
      _items = (result['data']['products'] as List).map((p) => ProductModel.fromJson(p)).toList();
      _wishlistIds.clear();
      for (var item in _items) {
        _wishlistIds.add(item.id);
      }
    }
    notifyListeners();
  }

  Future<void> toggleWishlist(String productId) async {
    // Optimistic update
    if (_wishlistIds.contains(productId)) {
      _wishlistIds.remove(productId);
      _items.removeWhere((p) => p.id == productId);
    } else {
      _wishlistIds.add(productId);
    }
    notifyListeners();

    final result = await _api.post(ApiConstants.wishlist, auth: true, body: {'productId': productId});

    if (result['success'] != true) {
      // Revert on failure
      await fetchWishlist();
    }
  }

  void clear() {
    _items = [];
    _wishlistIds.clear();
    notifyListeners();
  }
}
