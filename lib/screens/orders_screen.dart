import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../config/app_theme.dart';
import '../providers/order_provider.dart';
import '../widgets/shared_widgets.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});
  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<OrderProvider>().fetchOrders();
    });
  }

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat.currency(locale: 'en_PK', symbol: 'Rs. ', decimalDigits: 0);
    final dateFormat = DateFormat('dd MMM yyyy');

    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      appBar: AppBar(title: const Text('My Orders')),
      body: Consumer<OrderProvider>(
        builder: (_, orderProv, __) {
          if (orderProv.isLoading) {
            return const Center(child: CircularProgressIndicator(color: AppColors.primary));
          }
          if (orderProv.orders.isEmpty) {
            return EmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'No Orders Yet',
              subtitle: 'Your order history will appear here',
              buttonText: 'Start Shopping',
              onButtonTap: () => Navigator.pushReplacementNamed(context, '/main'),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: orderProv.orders.length,
            itemBuilder: (_, i) {
              final order = orderProv.orders[i];
              return GestureDetector(
                onTap: () => Navigator.pushNamed(context, '/order-detail', arguments: order.id),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.bgCard,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border.withValues(alpha: 0.5)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('#${order.orderNumber}', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600, fontSize: 14)),
                          _statusChip(order.status, order.statusLabel),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(dateFormat.format(order.createdAt), style: const TextStyle(color: AppColors.textHint, fontSize: 12)),
                      const SizedBox(height: 8),
                      Text('${order.items.length} item(s)', style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                      const Divider(color: AppColors.border, height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Total', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                          Text(formatter.format(order.totalPrice), style: GoogleFonts.outfit(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _statusChip(String status, String label) {
    Color color;
    switch (status) {
      case 'delivered': color = AppColors.success; break;
      case 'cancelled': color = AppColors.error; break;
      case 'shipped': color = AppColors.info; break;
      case 'processing': color = AppColors.warning; break;
      default: color = AppColors.textHint;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(8)),
      child: Text(label, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600)),
    );
  }
}
