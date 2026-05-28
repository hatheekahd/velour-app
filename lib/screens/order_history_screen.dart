import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../theme/app_theme.dart';
import '../services/firestore_service.dart';
import '../services/app_settings.dart';
import 'track_order_screen.dart';

class OrderHistoryScreen extends StatelessWidget {
  const OrderHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final firestoreService = FirestoreService();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back,
              color: AppColors.black, size: 24),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Order History',
            style: GoogleFonts.poppins(
                color: AppColors.black,
                fontWeight: FontWeight.bold,
                fontSize: 18)),
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: firestoreService.streamOrders(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }

          final orders = snapshot.data ?? [];

          if (orders.isEmpty) return _emptyState();

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: orders.length,
            itemBuilder: (_, i) => _OrderCard(order: orders[i]),
          );
        },
      ),
    );
  }

  Widget _emptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.receipt_long_outlined,
              size: 72, color: AppColors.grey.withOpacity(0.4)),
          const SizedBox(height: 16),
          Text('No orders yet',
              style: GoogleFonts.poppins(
                  color: AppColors.grey, fontSize: 16)),
          const SizedBox(height: 6),
          Text('Your order history will appear here',
              style: GoogleFonts.poppins(
                  color: AppColors.grey, fontSize: 13)),
        ],
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final Map<String, dynamic> order;
  const _OrderCard({required this.order});

  @override
  Widget build(BuildContext context) {
    final status = order['status'] as String? ?? 'Processing';
    final isDelivered = status == 'Delivered';
    final isCancelled = status == 'Cancelled';
    final statusColor = isDelivered
        ? const Color(0xFF2E7D32)
        : isCancelled
            ? const Color(0xFFB71C1C)
            : const Color(0xFFE65100); // orange for Processing

    // Format date from Firestore timestamp
    String dateStr = '';
    final createdAt = order['createdAt'];
    if (createdAt is Timestamp) {
      final dt = createdAt.toDate();
      final months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
      ];
      dateStr = '${dt.day.toString().padLeft(2, '0')} ${months[dt.month - 1]} ${dt.year}';
    }

    // Build items string from order items list
    final items = order['items'] as List<dynamic>? ?? [];
    final itemNames = items.map((i) => i['name'] as String? ?? '').join(', ');

    // Format total
    final total = (order['total'] as num?)?.toDouble() ?? 0;
    final totalStr = AppSettings().formatPrice(total);

    // Order ID (use docId or generate from hash)
    final orderId = '#VL-${(order['docId'] as String? ?? '').hashCode.abs() % 100000}';

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => TrackOrderScreen(order: order),
        ),
      ),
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
            await FirestoreService().cancelOrder(order['docId'] as String);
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
            }
          }
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 8,
              offset: const Offset(0, 2)),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header row ──────────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(orderId,
                    style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppColors.black)),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isDelivered
                            ? Icons.check_circle
                            : isCancelled
                                ? Icons.cancel
                                : Icons.access_time,
                        size: 12,
                        color: statusColor,
                      ),
                      const SizedBox(width: 4),
                      Text(status,
                          style: GoogleFonts.poppins(
                              color: statusColor,
                              fontSize: 11,
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),

            // ── Date ────────────────────────────────────
            if (dateStr.isNotEmpty)
              Row(children: [
                const Icon(Icons.calendar_today_outlined,
                    size: 13, color: AppColors.grey),
                const SizedBox(width: 5),
                Text(dateStr,
                    style: GoogleFonts.poppins(
                        color: AppColors.grey, fontSize: 12)),
              ]),
            const SizedBox(height: 10),

            // ── Divider ─────────────────────────────────
            const Divider(height: 1, color: Color(0xFFF0F0F0)),
            const SizedBox(height: 10),

            // ── Items ───────────────────────────────────
            Text('Items',
                style: GoogleFonts.poppins(
                    color: AppColors.grey,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5)),
            const SizedBox(height: 3),
            Text(itemNames.isNotEmpty ? itemNames : 'No items',
                style: GoogleFonts.poppins(
                    color: AppColors.darkGrey,
                    fontSize: 13,
                    height: 1.5)),
            const SizedBox(height: 10),

            // ── Total ───────────────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Total',
                    style: GoogleFonts.poppins(
                        color: AppColors.grey,
                        fontSize: 13,
                        fontWeight: FontWeight.w500)),
                Text(totalStr,
                    style: GoogleFonts.poppins(
                        color: AppColors.primary,
                        fontSize: 14,
                        fontWeight: FontWeight.bold)),
              ],
            ),

            if (isDelivered) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () {},
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.primary),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                  child: Text('Reorder',
                      style: GoogleFonts.poppins(
                          color: AppColors.primary,
                          fontSize: 13,
                          fontWeight: FontWeight.w600)),
                ),
              ),
            ],

            if (status == 'Processing') ...[
              const SizedBox(height: 12),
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
                      await FirestoreService().cancelOrder(order['docId'] as String);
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
          ],
        ),
      ),
    ),
  );
  }
}
