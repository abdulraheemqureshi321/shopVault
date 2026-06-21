import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../config/app_theme.dart';
import '../providers/order_provider.dart';

class OrderDetailScreen extends StatefulWidget {
  const OrderDetailScreen({super.key});
  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final orderId = ModalRoute.of(context)!.settings.arguments as String;
    context.read<OrderProvider>().fetchOrderDetail(orderId);
  }

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat.currency(locale: 'en_PK', symbol: 'Rs. ', decimalDigits: 0);
    final dateFormat = DateFormat('dd MMM yyyy, hh:mm a');

    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      appBar: AppBar(title: const Text('Order Details')),
      body: Consumer<OrderProvider>(
        builder: (_, orderProv, __) {
          final order = orderProv.selectedOrder;
          if (orderProv.isLoading || order == null) {
            return const Center(child: CircularProgressIndicator(color: AppColors.primary));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Order info card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: AppColors.bgCard, borderRadius: BorderRadius.circular(16)),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('#${order.orderNumber}', style: GoogleFonts.outfit(color: AppColors.primary, fontSize: 16, fontWeight: FontWeight.w600)),
                          _statusChip(order.status, order.statusLabel),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Placed on', style: const TextStyle(color: AppColors.textHint, fontSize: 12)),
                          Text(dateFormat.format(order.createdAt), style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Progress tracker
                if (order.status != 'cancelled') _buildProgressTracker(order.statusIndex),
                const SizedBox(height: 16),

                // Items
                Text('Items', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                const SizedBox(height: 10),
                ...order.items.map((item) => Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: AppColors.bgCard, borderRadius: BorderRadius.circular(12)),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: SizedBox(
                          width: 56, height: 56,
                          child: item.image.isNotEmpty
                              ? CachedNetworkImage(imageUrl: item.image, fit: BoxFit.cover)
                              : Container(color: AppColors.bgSurface, child: const Icon(Icons.image, color: AppColors.textHint, size: 20)),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.name, maxLines: 1, overflow: TextOverflow.ellipsis,
                                style: const TextStyle(color: AppColors.textPrimary, fontSize: 14, fontWeight: FontWeight.w500)),
                            Text('Qty: ${item.quantity}', style: const TextStyle(color: AppColors.textHint, fontSize: 12)),
                          ],
                        ),
                      ),
                      Text(formatter.format(item.price * item.quantity), style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600)),
                    ],
                  ),
                )),

                const SizedBox(height: 16),

                // Shipping
                Text('Shipping Address', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: AppColors.bgCard, borderRadius: BorderRadius.circular(12)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(order.shippingAddress.fullName, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w500)),
                      const SizedBox(height: 4),
                      Text(order.shippingAddress.formatted, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                      Text(order.shippingAddress.phone, style: const TextStyle(color: AppColors.textHint, fontSize: 12)),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Price breakdown
                Text('Payment Summary', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: AppColors.bgCard, borderRadius: BorderRadius.circular(12)),
                  child: Column(
                    children: [
                      _priceRow('Payment Method', order.paymentMethod == 'stripe' ? 'Card (Stripe)' : 'Cash on Delivery'),
                      _priceRow('Subtotal', formatter.format(order.itemsPrice)),
                      _priceRow('Shipping', order.shippingPrice == 0 ? 'FREE' : formatter.format(order.shippingPrice)),
                      _priceRow('Tax', formatter.format(order.taxPrice)),
                      const Divider(color: AppColors.border, height: 20),
                      _priceRow('Total', formatter.format(order.totalPrice), bold: true),
                    ],
                  ),
                ),

                // Cancel button
                if (['pending', 'confirmed'].contains(order.status)) ...[
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => _cancelOrder(order.id),
                      icon: const Icon(Icons.cancel_outlined, color: AppColors.error),
                      label: const Text('Cancel Order', style: TextStyle(color: AppColors.error)),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.error),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 32),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildProgressTracker(int currentStep) {
    final steps = ['Pending', 'Confirmed', 'Processing', 'Shipped', 'Delivered'];
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.bgCard, borderRadius: BorderRadius.circular(16)),
      child: Column(
        children: List.generate(steps.length, (i) {
          final isActive = i <= currentStep;
          final isLast = i == steps.length - 1;
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  Container(
                    width: 24, height: 24,
                    decoration: BoxDecoration(
                      color: isActive ? AppColors.primary : AppColors.bgSurface,
                      shape: BoxShape.circle,
                      border: Border.all(color: isActive ? AppColors.primary : AppColors.border),
                    ),
                    child: isActive ? const Icon(Icons.check, color: Colors.white, size: 14) : null,
                  ),
                  if (!isLast) Container(width: 2, height: 28, color: isActive ? AppColors.primary : AppColors.border),
                ],
              ),
              const SizedBox(width: 12),
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(steps[i], style: TextStyle(
                  color: isActive ? AppColors.textPrimary : AppColors.textHint,
                  fontSize: 14, fontWeight: isActive ? FontWeight.w500 : FontWeight.w400,
                )),
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget _priceRow(String label, String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: bold ? AppColors.textPrimary : AppColors.textSecondary, fontSize: 13, fontWeight: bold ? FontWeight.w600 : FontWeight.w400)),
          Text(value, style: TextStyle(color: bold ? AppColors.primary : AppColors.textPrimary, fontSize: bold ? 16 : 13, fontWeight: bold ? FontWeight.w700 : FontWeight.w400)),
        ],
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

  void _cancelOrder(String orderId) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.bgSecondary,
        title: const Text('Cancel Order?', style: TextStyle(color: AppColors.textPrimary)),
        content: const Text('Are you sure you want to cancel this order?', style: TextStyle(color: AppColors.textSecondary)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('No')),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await context.read<OrderProvider>().cancelOrder(orderId);
              if (mounted) {
                context.read<OrderProvider>().fetchOrderDetail(orderId);
              }
            },
            child: const Text('Yes, Cancel', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}
