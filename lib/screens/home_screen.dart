import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:intl/intl.dart';
import '../config/app_theme.dart';
import '../providers/product_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/wishlist_provider.dart';
import '../widgets/shared_widgets.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final PageController _bannerController = PageController();
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      final productProvider = context.read<ProductProvider>();
      productProvider.fetchCategories();
      productProvider.fetchFeaturedProducts();
      productProvider.fetchProducts(refresh: true);
      context.read<WishlistProvider>().fetchWishlist();
    }
  }

  @override
  void dispose() {
    _bannerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          backgroundColor: AppColors.bgCard,
          onRefresh: () async {
            final p = context.read<ProductProvider>();
            await Future.wait([p.fetchCategories(), p.fetchFeaturedProducts(), p.fetchProducts(refresh: true)]);
          },
          child: CustomScrollView(
            slivers: [
              // Header
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Hi, ${user?.name.split(' ').first ?? 'there'} 👋',
                                style: GoogleFonts.inter(fontSize: 14, color: AppColors.textSecondary)),
                            const SizedBox(height: 2),
                            Text('ShopVault', style: GoogleFonts.outfit(fontSize: 26, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                          ],
                        ),
                      ),
                      Container(
                        decoration: BoxDecoration(color: AppColors.bgCard, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
                        child: IconButton(icon: const Icon(Icons.notifications_outlined, color: AppColors.textPrimary), onPressed: () {}),
                      ),
                    ],
                  ),
                ),
              ),

              // Banner carousel
              SliverToBoxAdapter(child: _buildBanner()),

              // Categories
              const SliverToBoxAdapter(child: SectionHeader(title: 'Categories')),
              SliverToBoxAdapter(child: _buildCategories()),

              // Featured
              SliverToBoxAdapter(
                child: SectionHeader(title: 'Featured', actionText: 'See All', onAction: () {}),
              ),
              SliverToBoxAdapter(child: _buildFeatured()),

              // All Products
              const SliverToBoxAdapter(child: SectionHeader(title: 'All Products')),
              _buildProductGrid(),

              const SliverToBoxAdapter(child: SizedBox(height: 24)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBanner() {
    final List<Map<String, dynamic>> banners = [
      {'color1': 0xFF8B5CF6, 'color2': 0xFF6366F1, 'title': 'Summer Sale', 'sub': 'Up to 50% off on electronics', 'icon': Icons.bolt_rounded},
      {'color1': 0xFFF97316, 'color2': 0xFFEF4444, 'title': 'New Arrivals', 'sub': 'Explore the latest fashion trends', 'icon': Icons.auto_awesome},
      {'color1': 0xFF10B981, 'color2': 0xFF059669, 'title': 'Free Shipping', 'sub': 'On orders above Rs. 5,000', 'icon': Icons.local_shipping_rounded},
    ];

    return Column(
      children: [
        SizedBox(
          height: 190,
          child: PageView.builder(
            controller: _bannerController,
            itemCount: banners.length,
            itemBuilder: (_, i) {
              final b = banners[i];
              return Container(
                margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [Color(b['color1']), Color(b['color2'])]),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(b['title'], style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white), maxLines: 1, overflow: TextOverflow.ellipsis),
                          const SizedBox(height: 6),
                          Text(b['sub'], style: GoogleFonts.inter(fontSize: 13, color: Colors.white70), maxLines: 2, overflow: TextOverflow.ellipsis),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(8)),
                            child: const Text('Shop Now', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
                          ),
                        ],
                      ),
                    ),
                    Icon(b['icon'], color: Colors.white.withValues(alpha: 0.3), size: 80),
                  ],
                ),
              );
            },
          ),
        ),
        SmoothPageIndicator(
          controller: _bannerController,
          count: banners.length,
          effect: ExpandingDotsEffect(activeDotColor: AppColors.primary, dotColor: AppColors.border, dotHeight: 6, dotWidth: 6, expansionFactor: 3),
        ),
      ],
    );
  }

  Widget _buildCategories() {
    return Consumer<ProductProvider>(
      builder: (_, provider, __) {
        if (provider.categories.isEmpty) {
          return const SizedBox(height: 80, child: Center(child: CircularProgressIndicator(color: AppColors.primary)));
        }
        return SizedBox(
          height: 100,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: provider.categories.length,
            itemBuilder: (_, i) {
              final cat = provider.categories[i];
              return GestureDetector(
                onTap: () => Navigator.pushNamed(context, '/product-list', arguments: {'categoryId': cat.id, 'title': cat.name}),
                child: Container(
                  width: 76,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  child: Column(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: AppColors.bgCard,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: cat.image.isNotEmpty
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(15),
                                child: CachedNetworkImage(imageUrl: cat.image, fit: BoxFit.cover),
                              )
                            : Center(child: Text(cat.icon.isNotEmpty ? cat.icon : '📦', style: const TextStyle(fontSize: 24))),
                      ),
                      const SizedBox(height: 6),
                      Text(cat.name, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildFeatured() {
    return Consumer<ProductProvider>(
      builder: (_, provider, __) {
        if (provider.featuredProducts.isEmpty) return const SizedBox(height: 200);
        return SizedBox(
          height: 220,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: provider.featuredProducts.length,
            itemBuilder: (_, i) {
              final product = provider.featuredProducts[i];
              final formatter = NumberFormat.currency(locale: 'en_PK', symbol: 'Rs. ', decimalDigits: 0);
              return GestureDetector(
                onTap: () => Navigator.pushNamed(context, '/product-detail', arguments: product.id),
                child: Container(
                  width: 160,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(color: AppColors.bgCard, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border.withValues(alpha: 0.5))),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                          child: product.mainImage.isNotEmpty
                              ? CachedNetworkImage(imageUrl: product.mainImage, fit: BoxFit.cover, width: double.infinity)
                              : Container(color: AppColors.bgSurface),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(product.name, maxLines: 1, overflow: TextOverflow.ellipsis,
                                style: const TextStyle(color: AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w500)),
                            const SizedBox(height: 4),
                            Text(formatter.format(product.effectivePrice),
                                style: const TextStyle(color: AppColors.primary, fontSize: 14, fontWeight: FontWeight.w700)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildProductGrid() {
    return Consumer2<ProductProvider, WishlistProvider>(
      builder: (_, productProvider, wishlistProvider, __) {
        if (productProvider.isLoading && productProvider.products.isEmpty) {
          return const SliverToBoxAdapter(child: ShimmerGrid());
        }
        return SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverGrid(
            delegate: SliverChildBuilderDelegate(
              (_, i) {
                final product = productProvider.products[i];
                return ProductCard(
                  product: product,
                  isWishlisted: wishlistProvider.isInWishlist(product.id),
                  onTap: () => Navigator.pushNamed(context, '/product-detail', arguments: product.id),
                  onWishlistTap: () => wishlistProvider.toggleWishlist(product.id),
                );
              },
              childCount: productProvider.products.length,
            ),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, childAspectRatio: 0.62, crossAxisSpacing: 12, mainAxisSpacing: 12,
            ),
          ),
        );
      },
    );
  }
}
