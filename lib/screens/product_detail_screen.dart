import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../config/app_theme.dart';
import '../models/order_model.dart';
import '../providers/product_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/wishlist_provider.dart';
import '../services/api_service.dart';
import '../config/constants.dart';
import '../widgets/shared_widgets.dart';

class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({super.key});
  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int _selectedImageIndex = 0;
  String _selectedSize = '';
  int _selectedColorIndex = -1;
  int _quantity = 1;
  List<ReviewModel> _reviews = [];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final productId = ModalRoute.of(context)!.settings.arguments as String;
    context.read<ProductProvider>().fetchProductDetail(productId);
    _loadReviews(productId);
  }

  Future<void> _loadReviews(String productId) async {
    final result = await ApiService().get(ApiConstants.productReviews(productId));
    if (result['success'] == true && mounted) {
      setState(() {
        _reviews = (result['data']['reviews'] as List).map((r) => ReviewModel.fromJson(r)).toList();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat.currency(locale: 'en_PK', symbol: 'Rs. ', decimalDigits: 0);
    return Consumer<ProductProvider>(
      builder: (_, provider, __) {
        final product = provider.selectedProduct;
        if (provider.isLoading || product == null) {
          return Scaffold(
            backgroundColor: AppColors.bgPrimary,
            appBar: AppBar(backgroundColor: Colors.transparent),
            body: const Center(child: CircularProgressIndicator(color: AppColors.primary)),
          );
        }

        return Scaffold(
          backgroundColor: AppColors.bgPrimary,
          body: CustomScrollView(
            slivers: [
              // Image gallery
              SliverAppBar(
                expandedHeight: 360,
                pinned: true,
                backgroundColor: AppColors.bgSecondary,
                leading: _circleButton(Icons.arrow_back, () => Navigator.pop(context)),
                actions: [
                  Consumer<WishlistProvider>(
                    builder: (_, wishlist, __) => _circleButton(
                      wishlist.isInWishlist(product.id) ? Icons.favorite : Icons.favorite_border,
                      () => wishlist.toggleWishlist(product.id),
                      color: wishlist.isInWishlist(product.id) ? AppColors.error : null,
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    children: [
                      // Main image
                      PageView.builder(
                        itemCount: product.images.length.clamp(1, 100),
                        onPageChanged: (i) => setState(() => _selectedImageIndex = i),
                        itemBuilder: (_, i) => product.images.isNotEmpty
                            ? CachedNetworkImage(imageUrl: product.images[i], fit: BoxFit.cover)
                            : Container(color: AppColors.bgSurface),
                      ),
                      // Dots
                      if (product.images.length > 1)
                        Positioned(
                          bottom: 16,
                          left: 0,
                          right: 0,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(
                              product.images.length,
                              (i) => Container(
                                width: _selectedImageIndex == i ? 20 : 8,
                                height: 8,
                                margin: const EdgeInsets.symmetric(horizontal: 3),
                                decoration: BoxDecoration(
                                  color: _selectedImageIndex == i ? AppColors.primary : Colors.white38,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            ),
                          ),
                        ),
                      // Discount badge
                      if (product.hasDiscount)
                        Positioned(
                          top: 100,
                          left: 16,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(gradient: AppColors.orangeGradient, borderRadius: BorderRadius.circular(10)),
                            child: Text('-${product.discountPercent}% OFF', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13)),
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Brand & category
                      if (product.brand.isNotEmpty)
                        Text(product.brand.toUpperCase(), style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primary, letterSpacing: 1.2)),
                      const SizedBox(height: 8),

                      // Name
                      Text(product.name, style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                      const SizedBox(height: 12),

                      // Rating
                      Row(
                        children: [
                          ...List.generate(5, (i) => Icon(
                            i < product.ratings.round() ? Icons.star_rounded : Icons.star_border_rounded,
                            color: AppColors.starColor, size: 20,
                          )),
                          const SizedBox(width: 8),
                          Text('${product.ratings} (${product.numReviews} reviews)',
                              style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Price
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(formatter.format(product.effectivePrice),
                              style: GoogleFonts.outfit(fontSize: 28, fontWeight: FontWeight.w700, color: AppColors.primary)),
                          if (product.hasDiscount) ...[
                            const SizedBox(width: 12),
                            Text(formatter.format(product.price),
                                style: TextStyle(fontSize: 16, color: AppColors.textHint, decoration: TextDecoration.lineThrough)),
                          ],
                        ],
                      ),
                      const SizedBox(height: 8),

                      // Stock
                      Row(
                        children: [
                          Container(
                            width: 8, height: 8,
                            decoration: BoxDecoration(color: product.inStock ? AppColors.success : AppColors.error, shape: BoxShape.circle),
                          ),
                          const SizedBox(width: 6),
                          Text(product.inStock ? 'In Stock (${product.stock})' : 'Out of Stock',
                              style: TextStyle(color: product.inStock ? AppColors.success : AppColors.error, fontSize: 13)),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // Sizes
                      if (product.sizes.isNotEmpty) ...[
                        Text('Size', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          children: product.sizes.map((size) => GestureDetector(
                            onTap: () => setState(() => _selectedSize = size),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                              decoration: BoxDecoration(
                                color: _selectedSize == size ? AppColors.primary : AppColors.bgCard,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: _selectedSize == size ? AppColors.primary : AppColors.border),
                              ),
                              child: Text(size, style: TextStyle(color: _selectedSize == size ? Colors.white : AppColors.textPrimary, fontWeight: FontWeight.w500)),
                            ),
                          )).toList(),
                        ),
                        const SizedBox(height: 20),
                      ],

                      // Colors
                      if (product.colors.isNotEmpty) ...[
                        Text('Color', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 10,
                          children: List.generate(product.colors.length, (i) {
                            final c = product.colors[i];
                            final color = Color(int.parse('0xFF${c.hex.replaceAll('#', '')}'));
                            return GestureDetector(
                              onTap: () => setState(() => _selectedColorIndex = i),
                              child: Container(
                                width: 40, height: 40,
                                decoration: BoxDecoration(
                                  color: color, shape: BoxShape.circle,
                                  border: Border.all(color: _selectedColorIndex == i ? AppColors.primary : Colors.transparent, width: 2.5),
                                ),
                                child: _selectedColorIndex == i ? const Icon(Icons.check, color: Colors.white, size: 18) : null,
                              ),
                            );
                          }),
                        ),
                        const SizedBox(height: 20),
                      ],

                      // Quantity
                      Text('Quantity', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          _qtyButton(Icons.remove, () { if (_quantity > 1) setState(() => _quantity--); }),
                          Container(
                            width: 48,
                            alignment: Alignment.center,
                            child: Text('$_quantity', style: const TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w600)),
                          ),
                          _qtyButton(Icons.add, () { if (_quantity < product.stock) setState(() => _quantity++); }),
                        ],
                      ),

                      const SizedBox(height: 24),
                      const Divider(color: AppColors.border),
                      const SizedBox(height: 16),

                      // Description
                      Text('Description', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                      const SizedBox(height: 8),
                      Text(product.description, style: GoogleFonts.inter(fontSize: 14, color: AppColors.textSecondary, height: 1.6)),

                      // Reviews
                      if (_reviews.isNotEmpty) ...[
                        const SizedBox(height: 24),
                        const Divider(color: AppColors.border),
                        const SizedBox(height: 16),
                        Text('Reviews (${_reviews.length})', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                        const SizedBox(height: 12),
                        ...(_reviews.take(5).map((r) => Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(color: AppColors.bgCard, borderRadius: BorderRadius.circular(12)),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(children: [
                                CircleAvatar(radius: 16, backgroundColor: AppColors.primary, child: Text(r.userName[0].toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 14))),
                                const SizedBox(width: 8),
                                Expanded(child: Text(r.userName, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w500))),
                                ...List.generate(5, (i) => Icon(i < r.rating ? Icons.star_rounded : Icons.star_border_rounded, color: AppColors.starColor, size: 14)),
                              ]),
                              const SizedBox(height: 8),
                              Text(r.comment, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                            ],
                          ),
                        ))),
                      ],
                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ),
            ],
          ),
          // Bottom bar
          bottomNavigationBar: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.bgSecondary,
              border: Border(top: BorderSide(color: AppColors.border.withValues(alpha: 0.3))),
            ),
            child: SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Total Price', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                        Text(formatter.format(product.effectivePrice * _quantity),
                            style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.primary)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: GradientButton(
                      text: 'Add to Cart',
                      icon: Icons.shopping_bag_rounded,
                      height: 48,
                      onPressed: product.inStock ? () async {
                        final cart = context.read<CartProvider>();
                        final success = await cart.addToCart(
                          product.id,
                          quantity: _quantity,
                          size: _selectedSize,
                          color: _selectedColorIndex >= 0 ? product.colors[_selectedColorIndex].name : '',
                        );
                        if (success && mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('${product.name} added to cart!'), backgroundColor: AppColors.success),
                          );
                        }
                      } : null,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _circleButton(IconData icon, VoidCallback onTap, {Color? color}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.all(8),
        width: 40, height: 40,
        decoration: BoxDecoration(color: AppColors.bgSecondary.withValues(alpha: 0.8), shape: BoxShape.circle),
        child: Icon(icon, color: color ?? AppColors.textPrimary, size: 20),
      ),
    );
  }

  Widget _qtyButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40, height: 40,
        decoration: BoxDecoration(color: AppColors.bgCard, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppColors.border)),
        child: Icon(icon, color: AppColors.textPrimary, size: 20),
      ),
    );
  }
}
