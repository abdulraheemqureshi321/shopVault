import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/app_theme.dart';
import '../providers/wishlist_provider.dart';
import '../widgets/shared_widgets.dart';

class WishlistScreen extends StatefulWidget {
  const WishlistScreen({super.key});
  @override
  State<WishlistScreen> createState() => _WishlistScreenState();
}

class _WishlistScreenState extends State<WishlistScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<WishlistProvider>().fetchWishlist();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      appBar: AppBar(title: const Text('Wishlist')),
      body: Consumer<WishlistProvider>(
        builder: (_, wishlist, __) {
          if (wishlist.isLoading) {
            return const Center(child: CircularProgressIndicator(color: AppColors.primary));
          }
          if (wishlist.items.isEmpty) {
            return EmptyState(
              icon: Icons.favorite_outline,
              title: 'No Favorites Yet',
              subtitle: 'Save products you love for later',
              buttonText: 'Browse Products',
              onButtonTap: () => Navigator.pushReplacementNamed(context, '/main'),
            );
          }
          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, childAspectRatio: 0.62, crossAxisSpacing: 12, mainAxisSpacing: 12,
            ),
            itemCount: wishlist.items.length,
            itemBuilder: (_, i) {
              final product = wishlist.items[i];
              return ProductCard(
                product: product,
                isWishlisted: true,
                onTap: () => Navigator.pushNamed(context, '/product-detail', arguments: product.id),
                onWishlistTap: () => wishlist.toggleWishlist(product.id),
              );
            },
          );
        },
      ),
    );
  }
}
