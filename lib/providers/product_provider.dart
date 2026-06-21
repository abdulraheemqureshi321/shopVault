import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../models/category_model.dart';
import '../services/api_service.dart';
import '../config/constants.dart';

class ProductProvider extends ChangeNotifier {
  final ApiService _api = ApiService();

  List<ProductModel> _products = [];
  List<ProductModel> _featuredProducts = [];
  List<ProductModel> _searchResults = [];
  List<CategoryModel> _categories = [];
  ProductModel? _selectedProduct;
  bool _isLoading = false;
  bool _isSearching = false;
  final String _error = '';
  int _currentPage = 1;
  int _totalPages = 1;
  String _currentSort = 'newest';
  String? _currentCategory;

  List<ProductModel> get products => _products;
  List<ProductModel> get featuredProducts => _featuredProducts;
  List<ProductModel> get searchResults => _searchResults;
  List<CategoryModel> get categories => _categories;
  ProductModel? get selectedProduct => _selectedProduct;
  bool get isLoading => _isLoading;
  bool get isSearching => _isSearching;
  String get error => _error;
  bool get hasMore => _currentPage < _totalPages;

  Future<void> fetchProducts({bool refresh = false}) async {
    if (refresh) {
      _currentPage = 1;
      _products = [];
    }
    _isLoading = true;
    notifyListeners();

    final params = {
      'page': _currentPage.toString(),
      'limit': '20',
      'sort': _currentSort,
    };
    if (_currentCategory != null) params['category'] = _currentCategory!;

    final result = await _api.get(ApiConstants.products, queryParams: params);

    _isLoading = false;
    if (result['success'] == true) {
      final data = result['data'];
      final newProducts = (data['products'] as List).map((p) => ProductModel.fromJson(p)).toList();
      if (refresh) {
        _products = newProducts;
      } else {
        _products.addAll(newProducts);
      }
      _totalPages = data['pagination']['pages'] ?? 1;
    }
    notifyListeners();
  }

  Future<void> fetchFeaturedProducts() async {
    final result = await _api.get(ApiConstants.products, queryParams: {'featured': 'true', 'limit': '10'});
    if (result['success'] == true) {
      _featuredProducts = (result['data']['products'] as List).map((p) => ProductModel.fromJson(p)).toList();
      notifyListeners();
    }
  }

  Future<void> fetchCategories() async {
    final result = await _api.get(ApiConstants.categories);
    if (result['success'] == true) {
      _categories = (result['data']['categories'] as List).map((c) => CategoryModel.fromJson(c)).toList();
      notifyListeners();
    }
  }

  Future<void> fetchProductsByCategory(String categoryId) async {
    _currentCategory = categoryId;
    _isLoading = true;
    _products = [];
    _currentPage = 1;
    notifyListeners();

    final result = await _api.get(ApiConstants.productsByCategory(categoryId));
    _isLoading = false;
    if (result['success'] == true) {
      _products = (result['data']['products'] as List).map((p) => ProductModel.fromJson(p)).toList();
      _totalPages = result['data']['pagination']?['pages'] ?? 1;
    }
    notifyListeners();
  }

  Future<void> fetchProductDetail(String productId) async {
    _isLoading = true;
    notifyListeners();

    final result = await _api.get(ApiConstants.productDetail(productId));
    _isLoading = false;
    if (result['success'] == true) {
      _selectedProduct = ProductModel.fromJson(result['data']['product']);
    }
    notifyListeners();
  }

  Future<void> searchProducts(String query) async {
    if (query.isEmpty) {
      _searchResults = [];
      notifyListeners();
      return;
    }
    _isSearching = true;
    notifyListeners();

    final result = await _api.get(ApiConstants.searchProducts, queryParams: {'q': query});
    _isSearching = false;
    if (result['success'] == true) {
      _searchResults = (result['data']['products'] as List).map((p) => ProductModel.fromJson(p)).toList();
    }
    notifyListeners();
  }

  void setSort(String sort) {
    _currentSort = sort;
    fetchProducts(refresh: true);
  }

  void loadMore() {
    if (hasMore && !_isLoading) {
      _currentPage++;
      fetchProducts();
    }
  }

  void clearCategory() {
    _currentCategory = null;
  }

  void clearSearch() {
    _searchResults = [];
    notifyListeners();
  }
}
