import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../config/app_theme.dart';
import '../../config/constants.dart';
import '../../services/api_service.dart';

class AdminOrdersScreen extends StatefulWidget {
  const AdminOrdersScreen({super.key});
  @override
  State<AdminOrdersScreen> createState() => _AdminOrdersScreenState();
}

class _AdminOrdersScreenState extends State<AdminOrdersScreen> {
  List<dynamic> _orders = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  Future<void> _loadOrders() async {
    setState(() => _isLoading = true);
    final result = await ApiService().get(ApiConstants.adminOrders, auth: true);
    if (result['success'] == true && mounted) {
      setState(() { _orders = result['data']['orders'] ?? []; _isLoading = false; });
    } else {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat.currency(locale: 'en_PK', symbol: 'Rs. ', decimalDigits: 0);
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      appBar: AppBar(title: const Text('Manage Orders')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : _orders.isEmpty
              ? const Center(child: Text('No orders', style: TextStyle(color: AppColors.textHint)))
              : RefreshIndicator(
                  onRefresh: _loadOrders,
                  color: AppColors.primary,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _orders.length,
                    itemBuilder: (_, i) {
                      final o = _orders[i];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(color: AppColors.bgCard, borderRadius: BorderRadius.circular(12)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('#${o['orderNumber'] ?? ''}', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600)),
                                _statusChip(o['status'] ?? 'pending'),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text('Customer: ${o['user']?['name'] ?? 'N/A'}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                            Text('Total: ${formatter.format(o['totalPrice'] ?? 0)}', style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w500)),
                            const SizedBox(height: 10),
                            // Status update buttons
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: ['confirmed', 'processing', 'shipped', 'delivered'].map((s) => Padding(
                                  padding: const EdgeInsets.only(right: 6),
                                  child: ActionChip(
                                    label: Text(s, style: const TextStyle(fontSize: 11)),
                                    backgroundColor: o['status'] == s ? AppColors.primary : AppColors.bgSurface,
                                    labelStyle: TextStyle(color: o['status'] == s ? Colors.white : AppColors.textSecondary),
                                    side: BorderSide.none,
                                    onPressed: () => _updateStatus(o['_id'], s),
                                  ),
                                )).toList(),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
    );
  }

  Future<void> _updateStatus(String orderId, String status) async {
    await ApiService().put(ApiConstants.adminOrderStatus(orderId), auth: true, body: {'status': status});
    await _loadOrders();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Order updated to $status'), backgroundColor: AppColors.success));
    }
  }

  Widget _statusChip(String status) {
    Color color;
    switch (status) {
      case 'delivered': color = AppColors.success; break;
      case 'cancelled': color = AppColors.error; break;
      case 'shipped': color = AppColors.info; break;
      default: color = AppColors.warning;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(6)),
      child: Text(status, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600)),
    );
  }
}
