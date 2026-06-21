import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/app_theme.dart';
import '../providers/product_provider.dart';
import '../providers/wishlist_provider.dart';
import '../widgets/shared_widgets.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});
  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  bool _initialized = false;
  String _title = 'Products';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      if (args != null) {
        _title = args['title'] ?? 'Products';
        final categoryId = args['categoryId'] as String?;
        if (categoryId != null) {
          context.read<ProductProvider>().fetchProductsByCategory(categoryId);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      appBar: AppBar(
        title: Text(_title),
        actions: [
          IconButton(
            icon: const Icon(Icons.sort_rounded),
            onPressed: () => _showSortSheet(context),
          ),
        ],
      ),
      body: Consumer2<ProductProvider, WishlistProvider>(
        builder: (_, productProvider, wishlist, __) {
          if (productProvider.isLoading && productProvider.products.isEmpty) {
            return const ShimmerGrid();
          }
          if (productProvider.products.isEmpty) {
            return const EmptyState(
              icon: Icons.inventory_2_outlined,
              title: 'No Products',
              subtitle: 'No products found in this category',
            );
          }
          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, childAspectRatio: 0.62, crossAxisSpacing: 12, mainAxisSpacing: 12,
            ),
            itemCount: productProvider.products.length,
            itemBuilder: (_, i) {
              final product = productProvider.products[i];
              return ProductCard(
                product: product,
                isWishlisted: wishlist.isInWishlist(product.id),
                onTap: () => Navigator.pushNamed(context, '/product-detail', arguments: product.id),
                onWishlistTap: () => wishlist.toggleWishlist(product.id),
              );
            },
          );
        },
      ),
    );
  }

  void _showSortSheet(BuildContext context) {
    final options = [
      {'label': 'Newest', 'value': 'newest'},
      {'label': 'Price: Low to High', 'value': 'price_low'},
      {'label': 'Price: High to Low', 'value': 'price_high'},
      {'label': 'Top Rated', 'value': 'rating'},
      {'label': 'Most Popular', 'value': 'popular'},
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.bgSecondary,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Sort By', style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 16),
            ...options.map((o) => ListTile(
              title: Text(o['label']!, style: const TextStyle(color: AppColors.textPrimary)),
              trailing: const Icon(Icons.chevron_right, color: AppColors.textHint),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              onTap: () {
                context.read<ProductProvider>().setSort(o['value']!);
                Navigator.pop(context);
              },
            )),
          ],
        ),
      ),
    );
  }
}
