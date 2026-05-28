import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../models/product.dart';
import '../widgets/product_image.dart';
import '../services/firestore_service.dart';
import '../services/app_settings.dart';
import 'product_detail_screen.dart';
import 'search_screen.dart';
import 'profile_screen.dart';
import 'dart:convert';

class ProductsScreen extends StatefulWidget {
  final Function(Product, String) onAddToCart;
  final VoidCallback? onGoToProfile;
  final FirestoreService firestoreService;
  const ProductsScreen(
      {super.key,
      required this.onAddToCart,
      this.onGoToProfile,
      required this.firestoreService});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  String _cat = 'All';
  final List<String> _cats = ['All', 'Men', 'Woman', 'Kids'];

  List<Product> _filterByCategory(List<Product> products) =>
      _cat == 'All'
          ? products
          : products.where((p) => p.category == _cat).toList();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('VELOUR',
                        style: GoogleFonts.playfairDisplay(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: AppColors.black)),
                    Text('Style that speaks for itself',
                        style: GoogleFonts.poppins(
                            fontSize: 11, color: AppColors.grey)),
                  ],
                ),
                // Profile avatar — tap to go to profile
                GestureDetector(
                  onTap: () => widget.onGoToProfile != null
                      ? widget.onGoToProfile!()
                      : Navigator.push(context,
                          MaterialPageRoute(
                              builder: (_) =>
                                  const ProfileScreen())),
                  child: Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: AppColors.primary, width: 2.5),
                      boxShadow: [
                        BoxShadow(
                            color: Colors.black.withOpacity(0.15),
                            blurRadius: 10,
                            offset: const Offset(0, 3))
                      ],
                    ),
                    child: StreamBuilder<Map<String, dynamic>?>(
                      stream: widget.firestoreService.streamUserProfile(),
                      builder: (context, snapshot) {
                        final profilePhoto = snapshot.data?['profilePhoto'] as String?;
                        final isDark = Theme.of(context).brightness == Brightness.dark;
                        
                        return ClipOval(
                          child: profilePhoto != null && profilePhoto.isNotEmpty
                              ? Image.memory(
                                  base64Decode(profilePhoto),
                                  fit: BoxFit.cover,
                                  filterQuality: FilterQuality.high,
                                  errorBuilder: (_, __, ___) => Container(
                                      color: isDark ? const Color(0xFF2A2A2A) : AppColors.lightGrey,
                                      child: Icon(Icons.person,
                                          color: isDark ? Colors.white54 : AppColors.grey, size: 30)),
                                )
                              : Container(
                                  color: isDark ? const Color(0xFF2A2A2A) : AppColors.lightGrey,
                                  child: Icon(Icons.person,
                                      color: isDark ? Colors.white54 : AppColors.grey, size: 30)),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Search bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(
                          builder: (_) => const SearchScreen())),
                  child: Container(
                    height: 46,
                    decoration: BoxDecoration(
                      color: AppColors.lightGrey,
                      borderRadius: BorderRadius.circular(23),
                    ),
                    child: Row(children: [
                      const SizedBox(width: 14),
                      const Icon(Icons.search,
                          color: AppColors.grey, size: 20),
                      const SizedBox(width: 8),
                      Text('Search',
                          style: GoogleFonts.poppins(
                              color: AppColors.grey, fontSize: 14)),
                    ]),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(12)),
                child: const Icon(Icons.tune,
                    color: Colors.white, size: 20),
              ),
            ]),
          ),
          const SizedBox(height: 12),

          // Category chips
          SizedBox(
            height: 38,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _cats.length,
              itemBuilder: (_, i) {
                final cat = _cats[i];
                final sel = _cat == cat;
                return GestureDetector(
                  onTap: () => setState(() => _cat = cat),
                  child: Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 8),
                    decoration: BoxDecoration(
                      color: sel
                          ? AppColors.primary
                          : AppColors.lightGrey,
                      borderRadius: BorderRadius.circular(19),
                    ),
                    child: Text(cat,
                        style: GoogleFonts.poppins(
                            color: sel
                                ? Colors.white
                                : AppColors.darkGrey,
                            fontWeight: FontWeight.w500,
                            fontSize: 13)),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),

          // Product grid — powered by Firestore StreamBuilder
          Expanded(
            child: StreamBuilder<List<Product>>(
              stream: widget.firestoreService.streamProducts(),
              builder: (context, snapshot) {
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(
                        color: AppColors.primary),
                  );
                }

                final allProducts = snapshot.data ?? [];
                final filtered = _filterByCategory(allProducts);

                if (filtered.isEmpty) {
                  return Center(
                    child: Text('No products',
                        style: GoogleFonts.poppins(
                            color: AppColors.grey, fontSize: 14)),
                  );
                }

                return GridView.builder(
                  padding:
                      const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.72,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: filtered.length,
                  itemBuilder: (_, i) => _ProductCard(
                    product: filtered[i],
                    onAddToCart: widget.onAddToCart,
                    onFavToggle: () => setState(() =>
                        filtered[i].isFavorite =
                            !filtered[i].isFavorite),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  final Product product;
  final Function(Product, String) onAddToCart;
  final VoidCallback onFavToggle;

  const _ProductCard(
      {required this.product,
      required this.onAddToCart,
      required this.onFavToggle});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => ProductDetailScreen(
                    product: product,
                    onAddToCart: onAddToCart,
                  ))),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.07),
                blurRadius: 8,
                offset: const Offset(0, 2))
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // High-quality product image
            Expanded(
              flex: 6,
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(14)),
                child: ProductImage(
                  product: product,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            // Info
            Expanded(
              flex: 4,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(9, 7, 9, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(product.name,
                        style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.black),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                            AppSettings().formatPrice(product.price),
                            style: GoogleFonts.poppins(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary)),
                        Row(
                          mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                          children: [
                            Row(children: [
                              const Icon(Icons.star,
                                  size: 12,
                                  color: AppColors.starColor),
                              const SizedBox(width: 2),
                              Text(product.rating.toString(),
                                  style: GoogleFonts.poppins(
                                      fontSize: 11,
                                      color: AppColors.darkGrey,
                                      fontWeight:
                                          FontWeight.w500)),
                            ]),
                            GestureDetector(
                              onTap: onFavToggle,
                              child: Icon(
                                product.isFavorite
                                    ? Icons.favorite
                                    : Icons.favorite_border,
                                size: 18,
                                color: product.isFavorite
                                    ? AppColors.primary
                                    : AppColors.grey,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
