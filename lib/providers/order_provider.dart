import 'package:flutter/material.dart';
import '../models/order_model.dart';
import '../services/api_service.dart';
import '../config/constants.dart';

class OrderProvider extends ChangeNotifier {
  final ApiService _api = ApiService();

  List<OrderModel> _orders = [];
  OrderModel? _selectedOrder;
  bool _isLoading = false;

  List<OrderModel> get orders => _orders;
  OrderModel? get selectedOrder => _selectedOrder;
  bool get isLoading => _isLoading;

  Future<void> fetchOrders() async {
    _isLoading = true;
    notifyListeners();

    final result = await _api.get(ApiConstants.orders, auth: true);
    _isLoading = false;
    if (result['success'] == true) {
      _orders = (result['data']['orders'] as List).map((o) => OrderModel.fromJson(o)).toList();
    }
    notifyListeners();
  }

  Future<void> fetchOrderDetail(String orderId) async {
    _isLoading = true;
    notifyListeners();

    final result = await _api.get(ApiConstants.orderDetail(orderId), auth: true);
    _isLoading = false;
    if (result['success'] == true) {
      _selectedOrder = OrderModel.fromJson(result['data']['order']);
    }
    notifyListeners();
  }

  Future<OrderModel?> placeOrder({
    required Map<String, dynamic> shippingAddress,
    required String paymentMethod,
    Map<String, dynamic>? paymentResult,
  }) async {
    _isLoading = true;
    notifyListeners();

    final body = {
      'shippingAddress': shippingAddress,
      'paymentMethod': paymentMethod,
    };
    if (paymentResult != null) body['paymentResult'] = paymentResult;

    final result = await _api.post(ApiConstants.orders, body: body, auth: true);
    _isLoading = false;
    if (result['success'] == true) {
      final order = OrderModel.fromJson(result['data']['order']);
      _orders.insert(0, order);
      notifyListeners();
      return order;
    }
    notifyListeners();
    return null;
  }

  Future<bool> cancelOrder(String orderId) async {
    final result = await _api.put(ApiConstants.cancelOrder(orderId), auth: true);
    if (result['success'] == true) {
      final index = _orders.indexWhere((o) => o.id == orderId);
      if (index != -1) {
        await fetchOrders();
      }
      return true;
    }
    return false;
  }
}
