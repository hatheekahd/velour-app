import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../services/firestore_service.dart';
import '../services/app_settings.dart';
import 'add_address_screen.dart';
import 'payment_details_screen.dart';

class CheckoutScreen extends StatefulWidget {
  final List<Map<String, dynamic>> cartItems;
  final double subtotal;
  final FirestoreService firestoreService;

  const CheckoutScreen({
    super.key,
    required this.cartItems,
    required this.subtotal,
    required this.firestoreService,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  Map<String, dynamic>? _selectedCard;
  bool _saveDetails = true;
  double get _total => widget.subtotal + 300;
  Map<String, dynamic>? _deliveryAddress;

  void _openAddAddress() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AddAddressScreen(initialData: _deliveryAddress),
      ),
    );
    // The stream will auto-refresh the address after saving
  }

  void _pay() async {
    // Block if no delivery address
    if (_deliveryAddress == null || _deliveryAddress!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Please add a delivery address',
            style: GoogleFonts.poppins(color: Colors.white, fontSize: 13)),
        backgroundColor: const Color(0xFFB71C1C),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
      ));
      return;
    }

    if (_selectedCard == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Please add a payment method',
            style: GoogleFonts.poppins(color: Colors.white, fontSize: 13)),
        backgroundColor: const Color(0xFFB71C1C),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
      ));
      return;
    }

    final cardNum = _selectedCard!['number'] as String;
    final last4 = cardNum.length >= 4 ? cardNum.substring(cardNum.length - 4) : '';
    final cardType = _selectedCard!['type'] as String;

    // Place the order in Firestore
    await widget.firestoreService.placeOrder(
      cartItems: widget.cartItems,
      subtotal: widget.subtotal,
      deliveryFee: 300,
      total: _total,
      deliveryAddress: _deliveryAddress,
      cardLast4: last4,
      cardType: cardType,
    );

    if (!mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => _SuccessDialog(
        onGoBack: () =>
            Navigator.of(context).popUntil((r) => r.isFirst),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
              onPressed: () {}),
        ],
      ),
      body: StreamBuilder<Map<String, dynamic>?>(
        stream: widget.firestoreService.streamUserProfile(),
        builder: (context, profileSnap) {
          if (profileSnap.hasData && profileSnap.data != null) {
            final addr = profileSnap.data!['deliveryAddress'];
            if (addr is Map<String, dynamic> && addr.isNotEmpty) {
              _deliveryAddress = addr;
            }
          }

          return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Order summary
            Text('Order summary',
                style: GoogleFonts.poppins(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AppColors.black)),
            const SizedBox(height: 16),
            _row('Order', AppSettings().formatPrice(widget.subtotal)),
            const SizedBox(height: 8),
            _row('Delivery fees', AppSettings().formatPrice(300)),
            const Divider(height: 24),
            _row('Total :', AppSettings().formatPrice(_total),
                bold: true),
            const SizedBox(height: 6),
            _row('Estimated delivery time :', '3 – 5 days'),
            const SizedBox(height: 26),

            // ── Delivery Address ──────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('DELIVERY ADDRESS',
                    style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.grey,
                        letterSpacing: 0.8)),
                GestureDetector(
                  onTap: _openAddAddress,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.add, size: 14, color: AppColors.primary),
                      const SizedBox(width: 2),
                      Text('Add New',
                          style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            _deliveryAddress != null && _deliveryAddress!.isNotEmpty
                ? GestureDetector(
                    onTap: _openAddAddress,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFEEEEEE)),
                      ),
                      child: Row(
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
                                Text(_deliveryAddress!['name'] ?? '',
                                    style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.black)),
                                const SizedBox(height: 2),
                                Text(_deliveryAddress!['phone'] ?? '',
                                    style: GoogleFonts.poppins(fontSize: 12, color: AppColors.grey)),
                                const SizedBox(height: 2),
                                Text(
                                  '${_deliveryAddress!['address'] ?? ''}, ${_deliveryAddress!['city'] ?? ''}, ${_deliveryAddress!['postalCode'] ?? ''}',
                                  style: GoogleFonts.poppins(fontSize: 12, color: AppColors.darkGrey),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : GestureDetector(
                    onTap: _openAddAddress,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AppColors.primary.withOpacity(0.4),
                          style: BorderStyle.solid,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.location_on_outlined, size: 18, color: AppColors.primary.withOpacity(0.7)),
                          const SizedBox(width: 8),
                          Text('Add a delivery address',
                              style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w500)),
                        ],
                      ),
                    ),
                  ),
            const SizedBox(height: 26),

            // Payment methods
            Text('Payment methods',
                style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.black)),
            const SizedBox(height: 14),
            StreamBuilder<List<Map<String, dynamic>>>(
              stream: widget.firestoreService.streamCards(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 20),
                      child: CircularProgressIndicator(color: AppColors.primary),
                    ),
                  );
                }

                final cards = snapshot.data ?? [];

                if (cards.isEmpty) {
                  return Column(
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: Colors.red.shade400, width: 1.5),
                        ),
                        child: Column(
                          children: [
                            Text(
                              'No payment method added',
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Colors.red.shade700,
                              ),
                            ),
                            const SizedBox(height: 12),
                            GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => const PaymentDetailsScreen()),
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                                decoration: BoxDecoration(
                                  color: AppColors.primary,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.add, size: 16, color: Colors.white),
                                    const SizedBox(width: 4),
                                    Text(
                                      '+ Add Card',
                                      style: GoogleFonts.poppins(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  );
                }

                // Auto-select default card when the screen loads or update selection if invalid
                if (_selectedCard == null || !cards.any((c) => c['number'] == _selectedCard!['number'])) {
                  final defaultCard = cards.firstWhere(
                    (c) => c['isDefault'] == true,
                    orElse: () => cards.first,
                  );
                  _selectedCard = defaultCard;
                }

                return Column(
                  children: [
                    ...cards.map((card) {
                      final isSelected = _selectedCard != null && _selectedCard!['number'] == card['number'];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _PayCard(
                          selected: isSelected,
                          title: card['type'] == 'mastercard' ? 'Mastercard' : 'Visa',
                          number: card['number'] as String,
                          isMaster: card['type'] == 'mastercard',
                          onTap: () => setState(() => _selectedCard = card),
                        ),
                      );
                    }),
                    const SizedBox(height: 6),
                  ],
                );
              },
            ),

            // Save details
            Row(children: [
              Checkbox(
                value: _saveDetails,
                onChanged: (v) =>
                    setState(() => _saveDetails = v ?? false),
                activeColor: AppColors.primary,
                materialTapTargetSize:
                    MaterialTapTargetSize.shrinkWrap,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4)),
              ),
              Expanded(
                child: Text(
                    'Save the details for future payments',
                    style: GoogleFonts.poppins(
                        fontSize: 13,
                        color: AppColors.darkGrey)),
              ),
            ]),
            const SizedBox(height: 20),

            // Total price
            Text('Total Price',
                style: GoogleFonts.poppins(
                    fontSize: 12, color: AppColors.grey)),
            const SizedBox(height: 4),
            RichText(
              text: TextSpan(children: [
                TextSpan(
                  text: '${AppSettings().currSymbol} ',
                  style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary),
                ),
                TextSpan(
                  text: (_total * (AppSettings.exchangeRates[AppSettings().currency] ?? 1.0)).toStringAsFixed(2),
                  style: GoogleFonts.poppins(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: AppColors.black),
                ),
              ]),
            ),
            const SizedBox(height: 22),

            // Pay Now
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _pay,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.darkBrown,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28)),
                  padding:
                      const EdgeInsets.symmetric(vertical: 15),
                  elevation: 0,
                ),
                child: Text('Pay Now',
                    style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ),
      );
        },
      ),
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

// ── Payment card ────────────────────────────────────────
class _PayCard extends StatelessWidget {
  final bool selected;
  final String title;
  final String number;
  final bool isMaster;
  final VoidCallback onTap;

  const _PayCard(
      {required this.selected,
      required this.title,
      required this.number,
      required this.isMaster,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.darkBrown
              : AppColors.lightGrey,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(children: [
          // Card logo
          SizedBox(
            width: 50,
            height: 34,
            child: isMaster
                ? Stack(alignment: Alignment.center, children: [
                    Positioned(
                        left: 4,
                        child: Container(
                            width: 24,
                            height: 24,
                            decoration: const BoxDecoration(
                                color: Colors.red,
                                shape: BoxShape.circle))),
                    Positioned(
                        right: 4,
                        child: Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                                color: Colors.orange.shade400,
                                shape: BoxShape.circle))),
                  ])
                : Center(
                    child: Text('VISA',
                        style: GoogleFonts.poppins(
                            color: selected
                                ? Colors.white
                                : const Color(0xFF1A1F71),
                            fontWeight: FontWeight.w900,
                            fontSize: 15,
                            fontStyle: FontStyle.italic))),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: selected
                            ? Colors.white
                            : AppColors.black)),
                const SizedBox(height: 1),
                Text(number,
                    style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: selected
                            ? Colors.white60
                            : AppColors.grey)),
              ],
            ),
          ),
          // Radio dot
          Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                  color: selected
                      ? Colors.white
                      : AppColors.grey,
                  width: 2),
            ),
            child: selected
                ? Center(
                    child: Container(
                        width: 9,
                        height: 9,
                        decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle)))
                : null,
          ),
        ]),
      ),
    );
  }
}

// ── Success dialog ────────────────────────────────────────
class _SuccessDialog extends StatelessWidget {
  final VoidCallback onGoBack;
  const _SuccessDialog({required this.onGoBack});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22)),
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 70,
              height: 70,
              decoration: const BoxDecoration(
                  color: AppColors.primary, shape: BoxShape.circle),
              child: const Icon(Icons.check,
                  color: Colors.white, size: 40),
            ),
            const SizedBox(height: 18),
            Text('Success!',
                style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary)),
            const SizedBox(height: 10),
            Text(
                'Your payment was successful!\nA receipt has been sent to your email.',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: AppColors.darkGrey,
                    height: 1.6)),
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onGoBack,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28)),
                  padding:
                      const EdgeInsets.symmetric(vertical: 14),
                  elevation: 0,
                ),
                child: Text('Go Back',
                    style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 14)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
