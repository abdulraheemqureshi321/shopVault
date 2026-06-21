import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import '../config/app_theme.dart';
import '../providers/cart_provider.dart';
import '../widgets/shared_widgets.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});
  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      context.read<CartProvider>().fetchCart();
    }
  }

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat.currency(locale: 'en_PK', symbol: 'Rs. ', decimalDigits: 0);
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      appBar: AppBar(
        title: const Text('My Cart'),
        actions: [
          Consumer<CartProvider>(
            builder: (_, cart, __) => cart.items.isNotEmpty
                ? TextButton(
                    onPressed: () => _showClearDialog(context),
                    child: const Text('Clear All', style: TextStyle(color: AppColors.error, fontSize: 13)),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
      body: Consumer<CartProvider>(
        builder: (_, cart, __) {
          if (cart.isLoading) {
            return const Center(child: CircularProgressIndicator(color: AppColors.primary));
          }
          if (cart.isEmpty) {
            return EmptyState(
              icon: Icons.shopping_bag_outlined,
              title: 'Your Cart is Empty',
              subtitle: 'Start adding products to your cart',
              buttonText: 'Browse Products',
              onButtonTap: () => Navigator.pushReplacementNamed(context, '/main'),
            );
          }
          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: cart.items.length,
                  itemBuilder: (_, i) {
                    final item = cart.items[i];
                    return Dismissible(
                      key: Key(item.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(color: AppColors.error.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(16)),
                        child: const Icon(Icons.delete_outline, color: AppColors.error, size: 28),
                      ),
                      onDismissed: (_) => cart.removeItem(item.id),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.bgCard,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.border.withValues(alpha: 0.5)),
                        ),
                        child: Row(
                          children: [
                            // Image
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: SizedBox(
                                width: 80, height: 80,
                                child: item.product.mainImage.isNotEmpty
                                    ? CachedNetworkImage(imageUrl: item.product.mainImage, fit: BoxFit.cover)
                                    : Container(color: AppColors.bgSurface, child: const Icon(Icons.image, color: AppColors.textHint)),
                              ),
                            ),
                            const SizedBox(width: 12),
                            // Info
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(item.product.name, maxLines: 2, overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(color: AppColors.textPrimary, fontSize: 14, fontWeight: FontWeight.w500)),
                                  const SizedBox(height: 4),
                                  if (item.size.isNotEmpty || item.color.isNotEmpty)
                                    Text([if (item.size.isNotEmpty) 'Size: ${item.size}', if (item.color.isNotEmpty) 'Color: ${item.color}'].join(' · '),
                                        style: const TextStyle(color: AppColors.textHint, fontSize: 11)),
                                  const SizedBox(height: 8),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(formatter.format(item.itemTotal),
                                          style: const TextStyle(color: AppColors.primary, fontSize: 15, fontWeight: FontWeight.w700)),
                                      // Quantity controls
                                      Container(
                                        decoration: BoxDecoration(color: AppColors.bgSurface, borderRadius: BorderRadius.circular(10)),
                                        child: Row(
                                          children: [
                                            _qtyBtn(Icons.remove, () {
                                              if (item.quantity > 1) cart.updateQuantity(item.id, item.quantity - 1);
                                            }),
                                            SizedBox(
                                              width: 32,
                                              child: Text('${item.quantity}', textAlign: TextAlign.center,
                                                  style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600)),
                                            ),
                                            _qtyBtn(Icons.add, () => cart.updateQuantity(item.id, item.quantity + 1)),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              // Bottom summary
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.bgSecondary,
                  border: Border(top: BorderSide(color: AppColors.border.withValues(alpha: 0.3))),
                ),
                child: SafeArea(
                  child: Column(
                    children: [
                      _priceRow('Subtotal', formatter.format(cart.total)),
                      _priceRow('Shipping', cart.shippingPrice == 0 ? 'FREE' : formatter.format(cart.shippingPrice)),
                      _priceRow('Tax (5%)', formatter.format(cart.taxPrice)),
                      const Divider(color: AppColors.border, height: 20),
                      _priceRow('Total', formatter.format(cart.grandTotal), isTotal: true),
                      const SizedBox(height: 12),
                      GradientButton(
                        text: 'Proceed to Checkout',
                        icon: Icons.arrow_forward_rounded,
                        onPressed: () => Navigator.pushNamed(context, '/checkout'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _qtyBtn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(width: 32, height: 32, child: Icon(icon, color: AppColors.textPrimary, size: 16)),
    );
  }

  Widget _priceRow(String label, String value, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: isTotal ? AppColors.textPrimary : AppColors.textSecondary, fontSize: isTotal ? 16 : 14, fontWeight: isTotal ? FontWeight.w600 : FontWeight.w400)),
          Text(value, style: TextStyle(color: isTotal ? AppColors.primary : AppColors.textPrimary, fontSize: isTotal ? 18 : 14, fontWeight: isTotal ? FontWeight.w700 : FontWeight.w500)),
        ],
      ),
    );
  }

  void _showClearDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.bgSecondary,
        title: const Text('Clear Cart?', style: TextStyle(color: AppColors.textPrimary)),
        content: const Text('Remove all items from your cart?', style: TextStyle(color: AppColors.textSecondary)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              context.read<CartProvider>().clearCart();
              Navigator.pop(context);
            },
            child: const Text('Clear', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}
