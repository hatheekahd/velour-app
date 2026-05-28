import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../models/product.dart';
import '../widgets/product_image.dart';
import '../services/app_settings.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product product;
  final Function(Product, String) onAddToCart;

  const ProductDetailScreen(
      {super.key, required this.product, required this.onAddToCart});

  @override
  State<ProductDetailScreen> createState() =>
      _ProductDetailScreenState();
}

class _ProductDetailScreenState
    extends State<ProductDetailScreen> {
  late String _selectedSize;
  int _quantity = 1;

  @override
  void initState() {
    super.initState();
    _selectedSize = widget.product.sizes.first;
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, size: 24),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, size: 24),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // High-quality product image
            Center(
              child: Container(
                margin: const EdgeInsets.fromLTRB(24, 4, 24, 0),
                height: 300,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withOpacity(0.12),
                        blurRadius: 20,
                        offset: const Offset(0, 5))
                  ],
                ),
                child: ProductImage(
                  product: p,
                  height: 300,
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(p.name,
                      style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.black)),
                  const SizedBox(height: 8),
                  Row(children: [
                    const Icon(Icons.star,
                        size: 15, color: AppColors.starColor),
                    const SizedBox(width: 4),
                    Text('${p.rating}',
                        style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                            fontSize: 13)),
                    Text('  ·  26 reviews',
                        style: GoogleFonts.poppins(
                            color: AppColors.grey, fontSize: 12)),
                  ]),
                  const SizedBox(height: 12),
                  Text(p.description,
                      style: GoogleFonts.poppins(
                          color: AppColors.darkGrey,
                          fontSize: 13,
                          height: 1.7)),
                  const SizedBox(height: 20),

                  // Size selector
                  Text('Size',
                      style: GoogleFonts.poppins(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: AppColors.black)),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: p.sizes.map((s) {
                      final sel = _selectedSize == s;
                      return GestureDetector(
                        onTap: () =>
                            setState(() => _selectedSize = s),
                        child: AnimatedContainer(
                          duration:
                              const Duration(milliseconds: 150),
                          width: s == 'One Size' ? null : 48,
                          height: 40,
                          constraints: s == 'One Size'
                              ? const BoxConstraints(minWidth: 48)
                              : null,
                          padding: s == 'One Size'
                              ? const EdgeInsets.symmetric(
                                  horizontal: 14)
                              : EdgeInsets.zero,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: sel
                                ? AppColors.primary
                                : AppColors.lightGrey,
                            borderRadius:
                                BorderRadius.circular(8),
                            border: sel
                                ? null
                                : Border.all(
                                    color:
                                        AppColors.inputBorder),
                          ),
                          child: Text(s,
                              maxLines: 1,
                              softWrap: false,
                              style: GoogleFonts.poppins(
                                  color: sel
                                      ? Colors.white
                                      : AppColors.darkGrey,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13)),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),

                  // Quantity
                  Text('Quantity',
                      style: GoogleFonts.poppins(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: AppColors.black)),
                  const SizedBox(height: 10),
                  Row(children: [
                    _qtyBtn(Icons.remove, () {
                      if (_quantity > 1)
                        setState(() => _quantity--);
                    }),
                    Padding(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 20),
                      child: Text('$_quantity',
                          style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.bold)),
                    ),
                    _qtyBtn(Icons.add,
                        () => setState(() => _quantity++)),
                  ]),
                  const SizedBox(height: 24),

                  // Price + Add to cart
                  Row(children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 15),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                          AppSettings().formatPrice(p.price),
                          style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 13)),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          widget.onAddToCart(p, _selectedSize);
                          ScaffoldMessenger.of(context)
                            ..hideCurrentSnackBar()
                            ..showSnackBar(SnackBar(
                              content: Text('Added to cart!',
                                  style: GoogleFonts.poppins(
                                      color: Colors.white,
                                      fontSize: 13)),
                              backgroundColor: AppColors.primary,
                              duration:
                                  const Duration(seconds: 2),
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(12)),
                            ));
                        },
                        icon: const Icon(
                            Icons.shopping_bag_outlined,
                            size: 18),
                        label: Text('ADD TO CART',
                            style: GoogleFonts.poppins(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                letterSpacing: 0.3)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.darkBrown,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                              vertical: 15),
                          shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(12)),
                          elevation: 0,
                        ),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _qtyBtn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(8)),
        child: Icon(icon, color: Colors.white, size: 18),
      ),
    );
  }
}
