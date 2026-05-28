import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../theme/app_theme.dart';
import '../services/app_settings.dart';
import '../services/firestore_service.dart';

class TrackOrderScreen extends StatelessWidget {
  final Map<String, dynamic> order;
  const TrackOrderScreen({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final status = order['status'] as String? ?? 'Processing';
    final total = (order['total'] as num?)?.toDouble() ?? 0;
    final items = order['items'] as List<dynamic>? ?? [];
    final docId = order['docId'] as String? ?? '';

    // Order ID display
    final orderId = '#${docId.length >= 8 ? docId.substring(0, 8).toUpperCase() : docId.toUpperCase()}';

    // Format date
    String dateStr = '';
    final createdAt = order['createdAt'];
    if (createdAt is Timestamp) {
      final dt = createdAt.toDate();
      final months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
      dateStr = '${dt.day.toString().padLeft(2,'0')} ${months[dt.month-1]} ${dt.year}';
    }

    // Status steps
    final allSteps = ['Processing', 'Confirmed', 'Shipped', 'Delivered'];
    final isCancelled = status == 'Cancelled';
    final currentIndex = isCancelled ? -1 : allSteps.indexOf(status).clamp(0, 3);

    return Scaffold(
      backgroundColor: const Color(0xFFF2F4F8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.black, size: 22),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'TRACK ORDER',
          style: GoogleFonts.poppins(
            color: AppColors.black,
            fontWeight: FontWeight.bold,
            fontSize: 16,
            letterSpacing: 1.2,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // ── Order ID card ──────────────────────────────
            GestureDetector(
              onLongPress: () async {
                if (status == 'Processing') {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      title: Text('Cancel Order', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.black)),
                      content: Text('Are you sure you want to cancel this order? This action cannot be undone.', style: GoogleFonts.poppins(fontSize: 14, color: AppColors.darkGrey)),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx, false),
                          child: Text('No', style: GoogleFonts.poppins(color: AppColors.grey, fontWeight: FontWeight.w600)),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(ctx, true),
                          child: Text('Yes, Cancel', style: GoogleFonts.poppins(color: const Color(0xFFB71C1C), fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  );

                  if (confirm == true) {
                    await FirestoreService().cancelOrder(docId);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Order cancelled successfully', style: GoogleFonts.poppins(color: Colors.white)),
                          backgroundColor: const Color(0xFFB71C1C),
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          margin: const EdgeInsets.all(16),
                        ),
                      );
                      Navigator.pop(context);
                    }
                  }
                }
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Order ID',
                          style: GoogleFonts.poppins(
                              color: AppColors.grey, fontSize: 12)),
                      _StatusBadge(status: status),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(orderId,
                      style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.black)),
                  const Divider(height: 20, color: Color(0xFFF0F0F0)),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Total Amount',
                          style: GoogleFonts.poppins(
                              color: AppColors.grey, fontSize: 13)),
                      Text(
                        AppSettings().formatPrice(total),
                        style: GoogleFonts.poppins(
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold,
                            fontSize: 14),
                      ),
                    ],
                  ),
                  if (dateStr.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Order Date',
                            style: GoogleFonts.poppins(
                                color: AppColors.grey, fontSize: 13)),
                        Text(dateStr,
                            style: GoogleFonts.poppins(
                                color: AppColors.darkGrey, fontSize: 13)),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            ),
            const SizedBox(height: 16),

            // ── Delivery Address ──────────────────────────────
            if (order['deliveryAddress'] != null && (order['deliveryAddress'] as Map).isNotEmpty)
              ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Delivery Address',
                          style: GoogleFonts.poppins(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: AppColors.black)),
                      const SizedBox(height: 12),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: AppColors.primary.withOpacity(0.1),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.location_on, size: 18, color: AppColors.primary),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  (order['deliveryAddress']['name'] as String?) ?? '',
                                  style: GoogleFonts.poppins(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.black),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  (order['deliveryAddress']['phone'] as String?) ?? '',
                                  style: GoogleFonts.poppins(
                                      fontSize: 12,
                                      color: AppColors.grey),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${(order['deliveryAddress']['address'] as String?) ?? ''}, ${(order['deliveryAddress']['city'] as String?) ?? ''}, ${(order['deliveryAddress']['postalCode'] as String?) ?? ''}',
                                  style: GoogleFonts.poppins(
                                      fontSize: 12,
                                      color: AppColors.darkGrey),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],

            // ── Order Status timeline ──────────────────────
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Order Status',
                      style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppColors.black)),
                  const SizedBox(height: 16),
                  _TimelineStep(
                    icon: Icons.inventory_2_outlined,
                    label: 'Processing',
                    description: 'We received your order and are preparing it.',
                    isActive: currentIndex >= 0,
                    isCurrent: currentIndex == 0,
                    isLast: false,
                    color: const Color(0xFFFF9800),
                  ),
                  _TimelineStep(
                    icon: Icons.check_circle_outline,
                    label: 'Confirmed',
                    description: 'Your order has been confirmed and packed.',
                    isActive: currentIndex >= 1,
                    isCurrent: currentIndex == 1,
                    isLast: false,
                    color: const Color(0xFF2196F3),
                  ),
                  _TimelineStep(
                    icon: Icons.local_shipping_outlined,
                    label: 'Shipped',
                    description: 'Your order is on its way to you!',
                    isActive: currentIndex >= 2,
                    isCurrent: currentIndex == 2,
                    isLast: false,
                    color: const Color(0xFF9C27B0),
                  ),
                  _TimelineStep(
                    icon: Icons.home_outlined,
                    label: 'Delivered',
                    description: 'Your order has been successfully delivered.',
                    isActive: currentIndex >= 3,
                    isCurrent: currentIndex == 3,
                    isLast: true,
                    color: const Color(0xFF4CAF50),
                  ),
                ],
              ),
            ),
            if (isCancelled) ...[
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.cancel_outlined, color: Color(0xFFB71C1C), size: 18),
                  const SizedBox(width: 6),
                  Text(
                    'This order has been cancelled',
                    style: GoogleFonts.poppins(
                      color: const Color(0xFFB71C1C),
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ],

            const SizedBox(height: 16),

            // ── Items Ordered ──────────────────────────────
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Items Ordered',
                      style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppColors.black)),
                  const SizedBox(height: 12),
                  ...items.asMap().entries.map((entry) {
                    final index = entry.key;
                    final item = entry.value as Map<String, dynamic>;
                    final name = item['name'] as String? ?? '';
                    final size = item['selectedSize'] as String? ?? '';
                    final qty = item['quantity'] as int? ?? 1;
                    final price = (item['price'] as num?)?.toDouble() ?? 0;
                    final itemTotal = price * qty;

                    return Dismissible(
                      key: Key('${item['productId']}_$index'),
                      direction: status == 'Processing' ? DismissDirection.endToStart : DismissDirection.none,
                      confirmDismiss: (direction) async {
                        return await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            title: Text('Cancel Item', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.black)),
                            content: Text('Are you sure you want to cancel this item from your order?', style: GoogleFonts.poppins(fontSize: 14, color: AppColors.darkGrey)),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx, false),
                                child: Text('No', style: GoogleFonts.poppins(color: AppColors.grey, fontWeight: FontWeight.w600)),
                              ),
                              TextButton(
                                onPressed: () => Navigator.pop(ctx, true),
                                child: Text('Yes, Cancel', style: GoogleFonts.poppins(color: const Color(0xFFB71C1C), fontWeight: FontWeight.bold)),
                              ),
                            ],
                          ),
                        );
                      },
                      onDismissed: (direction) async {
                        final currentDeliveryFee = (order['deliveryFee'] as num?)?.toDouble() ?? 0.0;
                        await FirestoreService().removeOrderItem(docId, items, item, currentDeliveryFee);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Item cancelled successfully', style: GoogleFonts.poppins(color: Colors.white)),
                              backgroundColor: const Color(0xFFB71C1C),
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              margin: const EdgeInsets.all(16),
                            ),
                          );
                          Navigator.pop(context);
                        }
                      },
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFB71C1C),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.delete_outline, color: Colors.white),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF5F5F5),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.checkroom_outlined,
                                color: AppColors.grey, size: 22),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(name,
                                    style: GoogleFonts.poppins(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.black)),
                                Text(
                                  'Size: $size  •  Qty: $qty',
                                  style: GoogleFonts.poppins(
                                      fontSize: 11,
                                      color: AppColors.grey),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            AppSettings().formatPrice(itemTotal),
                            style: GoogleFonts.poppins(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary),
                          ),
                        ],
                      ),
                    ),
                    );
                  }).toList(),
                ],
              ),
            ),

            if (status == 'Processing') ...[
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        title: Text('Cancel Order', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.black)),
                        content: Text('Are you sure you want to cancel this order? This action cannot be undone.', style: GoogleFonts.poppins(fontSize: 14, color: AppColors.darkGrey)),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, false),
                            child: Text('No', style: GoogleFonts.poppins(color: AppColors.grey, fontWeight: FontWeight.w600)),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, true),
                            child: Text('Yes, Cancel', style: GoogleFonts.poppins(color: const Color(0xFFB71C1C), fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                    );

                    if (confirm == true) {
                      await FirestoreService().cancelOrder(docId);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Order cancelled successfully', style: GoogleFonts.poppins(color: Colors.white)),
                            backgroundColor: const Color(0xFFB71C1C),
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            margin: const EdgeInsets.all(16),
                          ),
                        );
                        Navigator.pop(context);
                      }
                    }
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.primary, width: 1.5),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: Text('Cancel Order',
                      style: GoogleFonts.poppins(
                          color: AppColors.primary,
                          fontSize: 14,
                          fontWeight: FontWeight.w600)),
                ),
              ),
            ],

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

// ── Status badge widget ────────────────────────────────────────
class _StatusBadge extends StatelessWidget {
  final String status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    Color color;
    IconData icon;
    if (status == 'Delivered') {
      color = const Color(0xFF2E7D32);
      icon = Icons.check_circle_outline;
    } else if (status == 'Cancelled') {
      color = const Color(0xFFB71C1C);
      icon = Icons.cancel_outlined;
    } else if (status == 'Shipped') {
      color = const Color(0xFF9C27B0);
      icon = Icons.local_shipping_outlined;
    } else if (status == 'Confirmed') {
      color = const Color(0xFF1565C0);
      icon = Icons.check_circle_outline;
    } else {
      color = const Color(0xFFE65100);
      icon = Icons.access_time;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(status,
              style: GoogleFonts.poppins(
                  color: color,
                  fontSize: 11,
                  fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

// ── Timeline step widget ───────────────────────────────────────
class _TimelineStep extends StatelessWidget {
  final IconData icon;
  final String label;
  final String description;
  final bool isActive;
  final bool isCurrent;
  final bool isLast;
  final Color color;

  const _TimelineStep({
    required this.icon,
    required this.label,
    required this.description,
    required this.isActive,
    required this.isCurrent,
    required this.isLast,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor = isActive ? color : const Color(0xFFE0E0E0);
    final textColor = isActive ? AppColors.black : AppColors.grey;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Icon + line column
        Column(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: isActive ? activeColor : const Color(0xFFF5F5F5),
                shape: BoxShape.circle,
              ),
              child: Icon(icon,
                  size: 18,
                  color: isActive ? Colors.white : const Color(0xFFBDBDBD)),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 40,
                color: isActive && !isCurrent
                    ? color.withOpacity(0.4)
                    : const Color(0xFFE0E0E0),
              ),
          ],
        ),
        const SizedBox(width: 14),
        // Label + description
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(label,
                        style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: textColor)),
                    if (isCurrent) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text('Current',
                            style: GoogleFonts.poppins(
                                fontSize: 10,
                                color: color,
                                fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(description,
                    style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: isActive
                            ? AppColors.grey
                            : const Color(0xFFBDBDBD),
                        height: 1.4)),
                if (!isLast) const SizedBox(height: 4),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
