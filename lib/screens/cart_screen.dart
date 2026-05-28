import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../models/product.dart';
import '../widgets/product_image.dart';
import '../services/firestore_service.dart';
import '../services/app_settings.dart';
import 'checkout_screen.dart';

class CartScreen extends StatelessWidget {
  final FirestoreService firestoreService;

  const CartScreen({
    super.key,
    required this.firestoreService,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: firestoreService.streamCart(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          );
        }

        final cartItems = snapshot.data ?? [];

        final subtotal = cartItems.fold<double>(
          0,
          (s, item) =>
              s +
              (item['price'] as num).toDouble() *
                  (item['quantity'] as int),
        );

        return SafeArea(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
              child: Row(children: [
                Text('MY CART',
                    style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                        color: AppColors.black)),
                if (cartItems.isNotEmpty) ...[
                  const SizedBox(width: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${cartItems.length} ${cartItems.length == 1 ? 'item' : 'items'}',
                      style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ]),
            ),
            const Divider(height: 1),
            Expanded(
              child: cartItems.isEmpty
                  ? _empty()
                  : ListView.separated(
                      padding: const EdgeInsets.all(14),
                      itemCount: cartItems.length,
                      separatorBuilder: (_, __) =>
                          const SizedBox(height: 8),
                      itemBuilder: (_, i) => _CartTile(
                        item: cartItems[i],
                        onRemove: () {
                          firestoreService
                              .removeFromCart(cartItems[i]['docId']);
                        },
                        onIncrement: () {
                          firestoreService
                              .incrementCartItem(cartItems[i]['docId']);
                        },
                        onDecrement: () {
                          firestoreService.decrementCartItem(
                            cartItems[i]['docId'],
                            cartItems[i]['quantity'] as int,
                          );
                        },
                      ),
                    ),
            ),
            if (cartItems.isNotEmpty)
              _Summary(
                subtotal: subtotal,
                onCheckout: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CheckoutScreen(
                      cartItems: cartItems,
                      subtotal: subtotal,
                      firestoreService: firestoreService,
                    ),
                  ),
                ),
              ),
          ]),
        );
      },
    );
  }

  Widget _empty() {
    return Center(
      child: Column(mainAxisAlignment: MainAxisAlignment.center,
          children: [
        Icon(Icons.shopping_bag_outlined,
            size: 72, color: AppColors.grey.withOpacity(0.4)),
        const SizedBox(height: 14),
        Text('Your cart is empty',
            style: GoogleFonts.poppins(
                color: AppColors.grey, fontSize: 16)),
        const SizedBox(height: 4),
        Text('Add items to get started',
            style: GoogleFonts.poppins(
                color: AppColors.grey, fontSize: 13)),
      ]),
    );
  }
}

class _CartTile extends StatelessWidget {
  final Map<String, dynamic> item;
  final VoidCallback onRemove;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  const _CartTile({
    required this.item,
    required this.onRemove,
    required this.onIncrement,
    required this.onDecrement,
  });

  @override
  Widget build(BuildContext context) {
    final price = (item['price'] as num).toDouble();
    final quantity = item['quantity'] as int;
    final lineTotal = price * quantity;
    final name = item['name'] as String;
    final size = item['selectedSize'] as String;
    final imageAsset = item['imageAsset'] as String;

    // Build a minimal Product for the ProductImage widget
    final product = Product(
      id: item['productId'] as String,
      name: name,
      price: price,
      rating: 0,
      imageAsset: imageAsset,
      description: '',
      sizes: [],
      category: '',
    );

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 7,
              offset: const Offset(0, 2))
        ],
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
        // ── Product image ──────────────────────────
        ClipRRect(
          borderRadius: BorderRadius.circular(9),
          child: ProductImage(
            product: product,
            width: 72,
            height: 72,
            fit: BoxFit.cover,
          ),
        ),
        const SizedBox(width: 12),

        // ── Name / size / price ────────────────────
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(name,
                        style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w600),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                  ),
                  // ── Remove button ──────────────
                  GestureDetector(
                    onTap: onRemove,
                    child: const Padding(
                      padding: EdgeInsets.only(left: 6),
                      child: Icon(Icons.close,
                          color: AppColors.grey, size: 18),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 3),
              // Size badge
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.lightGrey,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text('Size: $size',
                    style: GoogleFonts.poppins(
                        fontSize: 11, color: AppColors.darkGrey)),
              ),
              const SizedBox(height: 8),

              // ── Price + qty stepper ────────────
              Row(
                mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    AppSettings().formatPrice(lineTotal),
                    style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary),
                  ),
                  // Quantity stepper
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.lightGrey,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _stepBtn(
                          icon: Icons.remove,
                          onTap: onDecrement,
                          enabled: quantity > 1,
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12),
                          child: Text(
                            '$quantity',
                            style: GoogleFonts.poppins(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: AppColors.black),
                          ),
                        ),
                        _stepBtn(
                          icon: Icons.add,
                          onTap: onIncrement,
                          enabled: true,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ]),
    );
  }

  Widget _stepBtn({
    required IconData icon,
    required VoidCallback onTap,
    required bool enabled,
  }) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: enabled ? AppColors.primary : AppColors.lightGrey,
          borderRadius: BorderRadius.circular(7),
        ),
        child: Icon(icon,
            size: 16,
            color: enabled ? Colors.white : AppColors.grey),
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  final double subtotal;
  final VoidCallback onCheckout;

  const _Summary({required this.subtotal, required this.onCheckout});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.07),
              blurRadius: 12,
              offset: const Offset(0, -3))
        ],
      ),
      child: Column(children: [
        _row('Order', AppSettings().formatPrice(subtotal)),
        const SizedBox(height: 8),
        _row('Delivery fees', AppSettings().formatPrice(300)),
        const Divider(height: 24),
        _row(
            'Total :',
            AppSettings().formatPrice(subtotal + 300),
            bold: true),
        const SizedBox(height: 14),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: onCheckout,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28)),
              padding:
                  const EdgeInsets.symmetric(vertical: 14),
              elevation: 0,
            ),
            child: Text('PROCEED TO CHECKOUT',
                style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.8,
                    fontSize: 14)),
          ),
        ),
      ]),
    );
  }

  Widget _row(String l, String v, {bool bold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(l,
            style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight:
                    bold ? FontWeight.bold : FontWeight.normal,
                color: AppColors.darkGrey)),
        Text(v,
            style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight:
                    bold ? FontWeight.bold : FontWeight.normal,
                color: AppColors.black)),
      ],
    );
  }
}
