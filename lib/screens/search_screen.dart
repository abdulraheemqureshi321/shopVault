import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/app_theme.dart';
import '../providers/product_provider.dart';
import '../providers/wishlist_provider.dart';
import '../widgets/shared_widgets.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: SafeArea(
        child: Column(
          children: [
            // Search bar
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                controller: _searchController,
                style: const TextStyle(color: AppColors.textPrimary),
                decoration: InputDecoration(
                  hintText: 'Search products...',
                  prefixIcon: const Icon(Icons.search, color: AppColors.textHint),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close, color: AppColors.textHint, size: 20),
                          onPressed: () {
                            _searchController.clear();
                            context.read<ProductProvider>().clearSearch();
                            setState(() {});
                          },
                        )
                      : null,
                ),
                onChanged: (q) {
                  setState(() {});
                  if (q.length >= 2) {
                    context.read<ProductProvider>().searchProducts(q);
                  }
                },
              ),
            ),

            // Results
            Expanded(
              child: Consumer2<ProductProvider, WishlistProvider>(
                builder: (_, provider, wishlist, __) {
                  if (_searchController.text.isEmpty) {
                    return const EmptyState(icon: Icons.search_rounded, title: 'Search Products', subtitle: 'Find what you\'re looking for');
                  }
                  if (provider.isSearching) {
                    return const Center(child: CircularProgressIndicator(color: AppColors.primary));
                  }
                  if (provider.searchResults.isEmpty) {
                    return const EmptyState(icon: Icons.search_off_rounded, title: 'No Results', subtitle: 'Try a different search term');
                  }
                  return GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2, childAspectRatio: 0.62, crossAxisSpacing: 12, mainAxisSpacing: 12,
                    ),
                    itemCount: provider.searchResults.length,
                    itemBuilder: (_, i) {
                      final product = provider.searchResults[i];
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
            ),
          ],
        ),
      ),
    );
  }
}
