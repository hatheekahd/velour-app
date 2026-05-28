import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../services/firestore_service.dart';

class PaymentDetailsScreen extends StatefulWidget {
  const PaymentDetailsScreen({super.key});

  @override
  State<PaymentDetailsScreen> createState() =>
      _PaymentDetailsScreenState();
}

class _PaymentDetailsScreenState extends State<PaymentDetailsScreen> {
  final FirestoreService _firestoreService = FirestoreService();

  @override
  Widget build(BuildContext context) {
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
        title: Text('Payment Details',
            style: GoogleFonts.poppins(
                color: AppColors.black,
                fontWeight: FontWeight.bold,
                fontSize: 18)),
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: _firestoreService.streamCards(),
        builder: (context, snapshot) {
          final isLoading = snapshot.connectionState == ConnectionState.waiting;
          final cards = snapshot.data ?? [];

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // ── Section header ───────────────────────────
              Text('Saved Cards',
                  style: GoogleFonts.poppins(
                      color: AppColors.grey,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2)),
              const SizedBox(height: 12),

              // ── Cards ────────────────────────────────────
              if (isLoading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: CircularProgressIndicator(color: AppColors.primary),
                  ),
                )
              else if (cards.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Center(
                    child: Text(
                      'No saved cards. Please add your card details.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        color: AppColors.grey,
                        fontSize: 13,
                      ),
                    ),
                  ),
                )
              else
                ...cards.map((card) => _CardTile(
                      card: card,
                      onSetDefault: () async {
                        final updated = cards.map((c) {
                          return {
                            ...c,
                            'isDefault': c['number'] == card['number'],
                          };
                        }).toList();
                        await _firestoreService.saveCards(updated);
                      },
                      onDelete: () async {
                        final updated = cards.where((c) => c['number'] != card['number']).toList();
                        // If we removed the default card and there are remaining cards, make the first one default
                        if (card['isDefault'] == true && updated.isNotEmpty) {
                          updated[0]['isDefault'] = true;
                        }
                        await _firestoreService.saveCards(updated);
                      },
                    )),

              const SizedBox(height: 20),

              // ── Add new card ──────────────────────────────
              GestureDetector(
                onTap: () => _showAddCardDialog(context),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                        color: AppColors.primary.withOpacity(0.4),
                        width: 1.5,
                        style: BorderStyle.solid),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle),
                        child: const Icon(Icons.add,
                            color: Colors.white, size: 18),
                      ),
                      const SizedBox(width: 10),
                      Text('Add New Card',
                          style: GoogleFonts.poppins(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                              fontSize: 14)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 28),

              // ── Security note ─────────────────────────────
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.06),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.shield_outlined,
                        color: AppColors.primary, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Your payment information is encrypted and stored securely. We never store your full card number.',
                        style: GoogleFonts.poppins(
                            color: AppColors.darkGrey,
                            fontSize: 12,
                            height: 1.5),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showAddCardDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddCardSheet(
        onAdd: (card) async {
          final currentCards = await _firestoreService.streamCards().first;
          final updatedCards = List<Map<String, dynamic>>.from(currentCards);
          
          if (updatedCards.isEmpty) {
            card['isDefault'] = true;
          }
          updatedCards.add(card);

          await _firestoreService.saveCards(updatedCards);

          if (!context.mounted) return;
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('Card added successfully!',
                style: GoogleFonts.poppins(
                    color: Colors.white, fontSize: 13)),
            backgroundColor: const Color(0xFF2E7D32),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10)),
          ));
        },
      ),
    );
  }
}

// ── Card tile ─────────────────────────────────────────────
class _CardTile extends StatelessWidget {
  final Map<String, dynamic> card;
  final VoidCallback onSetDefault;
  final VoidCallback onDelete;

  const _CardTile(
      {required this.card,
      required this.onSetDefault,
      required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final isMaster = card['type'] == 'mastercard';
    final isDefault = card['isDefault'] as bool;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDefault ? AppColors.darkBrown : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.07),
              blurRadius: 10,
              offset: const Offset(0, 3)),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Card logo
                isMaster
                    ? Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                              width: 28,
                              height: 28,
                              decoration: const BoxDecoration(
                                  color: Colors.red,
                                  shape: BoxShape.circle)),
                          Positioned(
                            left: 14,
                            child: Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                    color: Colors.orange.shade400,
                                    shape: BoxShape.circle)),
                          ),
                        ],
                      )
                    : Text('VISA',
                        style: GoogleFonts.poppins(
                            color: isDefault
                                ? Colors.white
                                : const Color(0xFF1A1F71),
                            fontWeight: FontWeight.w900,
                            fontSize: 18,
                            fontStyle: FontStyle.italic)),
                if (isDefault)
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.18),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text('Default',
                        style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w600)),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            Text(card['number'] as String,
                style: GoogleFonts.poppins(
                    color: isDefault ? Colors.white : AppColors.black,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 2)),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text('CARD HOLDER',
                      style: GoogleFonts.poppins(
                          color: isDefault
                              ? Colors.white60
                              : AppColors.grey,
                          fontSize: 10,
                          letterSpacing: 0.8)),
                  Text(card['holder'] as String,
                      style: GoogleFonts.poppins(
                          color: isDefault
                              ? Colors.white
                              : AppColors.darkGrey,
                          fontSize: 13,
                          fontWeight: FontWeight.w500)),
                ]),
                Column(crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                  Text('EXPIRES',
                      style: GoogleFonts.poppins(
                          color: isDefault
                              ? Colors.white60
                              : AppColors.grey,
                          fontSize: 10,
                          letterSpacing: 0.8)),
                  Text(card['expiry'] as String,
                      style: GoogleFonts.poppins(
                          color: isDefault
                              ? Colors.white
                              : AppColors.darkGrey,
                          fontSize: 13,
                          fontWeight: FontWeight.w500)),
                ]),
              ],
            ),
            const SizedBox(height: 14),
            Row(children: [
              if (!isDefault)
                Expanded(
                  child: GestureDetector(
                    onTap: onSetDefault,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: Text('Set as Default',
                            style: GoogleFonts.poppins(
                                color: AppColors.primary,
                                fontSize: 12,
                                fontWeight: FontWeight.w600)),
                      ),
                    ),
                  ),
                ),
              if (!isDefault) const SizedBox(width: 10),
              GestureDetector(
                onTap: onDelete,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: isDefault
                        ? Colors.white.withOpacity(0.12)
                        : Colors.red.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text('Remove',
                      style: GoogleFonts.poppins(
                          color: isDefault ? Colors.white : Colors.red,
                          fontSize: 12,
                          fontWeight: FontWeight.w600)),
                ),
              ),
            ]),
          ],
        ),
      ),
    );
  }
}

// ── Add card bottom sheet ──────────────────────────────────
class _AddCardSheet extends StatefulWidget {
  final Function(Map<String, dynamic>) onAdd;
  const _AddCardSheet({required this.onAdd});

  @override
  State<_AddCardSheet> createState() => _AddCardSheetState();
}

class _AddCardSheetState extends State<_AddCardSheet> {
  final _numCtrl    = TextEditingController();
  final _nameCtrl   = TextEditingController();
  final _expiryCtrl = TextEditingController();
  final _cvvCtrl    = TextEditingController();
  String _selectedCardType = 'visa';
  String _expiryValue = '';
  bool _usePickerMode = true; // true = Pick, false = Manual

  final Map<String, String?> _errors = {
    'number': null,
    'name': null,
    'expiry': null,
    'cvv': null,
  };

  @override
  void dispose() {
    _numCtrl.dispose(); _nameCtrl.dispose();
    _expiryCtrl.dispose(); _cvvCtrl.dispose();
    super.dispose();
  }

  bool _isPastDate(int month, int year) {
    final now = DateTime.now();
    final currentYear = now.year;
    final currentMonth = now.month;

    if (year < currentYear) {
      return true;
    } else if (year == currentYear && month < currentMonth) {
      return true;
    }
    return false;
  }

  String get _resolvedExpiry {
    if (_usePickerMode) return _expiryValue;
    return _expiryCtrl.text.trim();
  }

  void _openExpiryPicker() async {
    int? initialMonth;
    int? initialYear;

    if (_expiryValue.isNotEmpty) {
      final parts = _expiryValue.split('/');
      if (parts.length == 2) {
        initialMonth = int.tryParse(parts[0]);
        initialYear = int.tryParse('20${parts[1]}');
      }
    }

    final result = await showModalBottomSheet<Map<String, int>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _MonthYearPickerSheet(
        initialMonth: initialMonth,
        initialYear: initialYear,
      ),
    );

    if (result != null) {
      final month = result['month']!;
      final year = result['year']!;
      final formatted = '${month.toString().padLeft(2, '0')}/${year.toString().substring(2)}';

      setState(() {
        _expiryValue = formatted;
        _errors['expiry'] = null;
      });
    }
  }

  Widget _cardTypeDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: AppColors.lightGrey,
        borderRadius: BorderRadius.circular(10),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedCardType,
          isExpanded: true,
          icon: const Icon(Icons.keyboard_arrow_down, color: AppColors.grey),
          dropdownColor: Colors.white,
          style: GoogleFonts.poppins(fontSize: 14, color: AppColors.black),
          items: const [
            DropdownMenuItem(value: 'visa', child: Text('Visa')),
            DropdownMenuItem(value: 'mastercard', child: Text('Mastercard')),
          ],
          onChanged: (val) {
            if (val != null) {
              setState(() {
                _selectedCardType = val;
              });
            }
          },
        ),
      ),
    );
  }

  Widget _tappableField({
    required String value,
    required String hint,
    required VoidCallback onTap,
    String? errorText,
  }) {
    final hasValue = value.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: onTap,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              color: AppColors.lightGrey,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: errorText != null ? AppColors.primary : Colors.transparent,
                width: errorText != null ? 1.5 : 0.0,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  hasValue ? value : hint,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: hasValue ? AppColors.black : AppColors.grey,
                  ),
                ),
                const Icon(
                  Icons.calendar_today_outlined,
                  color: AppColors.grey,
                  size: 16,
                ),
              ],
            ),
          ),
        ),
        if (errorText != null) ...[
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.only(left: 4),
            child: Text(
              errorText,
              style: GoogleFonts.poppins(
                color: AppColors.primary,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _expiryModeToggle() {
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: () {
              if (!_usePickerMode) {
                setState(() {
                  _usePickerMode = true;
                  _expiryCtrl.clear();
                  _errors['expiry'] = null;
                });
              }
            },
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 7),
              decoration: BoxDecoration(
                color: _usePickerMode ? AppColors.primary : AppColors.lightGrey,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text(
                  'Pick',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _usePickerMode ? Colors.white : AppColors.grey,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: GestureDetector(
            onTap: () {
              if (_usePickerMode) {
                setState(() {
                  _usePickerMode = false;
                  _expiryValue = '';
                  _errors['expiry'] = null;
                });
              }
            },
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 7),
              decoration: BoxDecoration(
                color: !_usePickerMode ? AppColors.primary : AppColors.lightGrey,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text(
                  'Manual',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: !_usePickerMode ? Colors.white : AppColors.grey,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _expiryField() {
    if (_usePickerMode) {
      return _tappableField(
        value: _expiryValue,
        hint: 'MM/YY',
        onTap: _openExpiryPicker,
        errorText: _errors['expiry'],
      );
    } else {
      return _input(_expiryCtrl, 'MM/YY', TextInputType.number, 'expiry');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
          20, 16, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40, height: 4,
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2)),
          ),
          Text('Add New Card',
              style: GoogleFonts.poppins(
                  fontSize: 17, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          _input(_numCtrl, 'Card Number', TextInputType.number, 'number'),
          const SizedBox(height: 12),
          _input(_nameCtrl, 'Card Holder Name', TextInputType.name, 'name'),
          const SizedBox(height: 12),
          _cardTypeDropdown(),
          const SizedBox(height: 12),
          _expiryModeToggle(),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _expiryField()),
              const SizedBox(width: 12),
              Expanded(
                child: _input(
                  _cvvCtrl,
                  'CVV',
                  TextInputType.number,
                  'cvv',
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                final number = _numCtrl.text.replaceAll(' ', '').trim();
                final name = _nameCtrl.text.trim();
                final cvv = _cvvCtrl.text.trim();
                final expiry = _resolvedExpiry;

                setState(() {
                  _errors['number'] = null;
                  _errors['name'] = null;
                  _errors['expiry'] = null;
                  _errors['cvv'] = null;
                });

                bool isValid = true;

                if (name.isEmpty) {
                  setState(() => _errors['name'] = 'Card holder name is required');
                  isValid = false;
                }

                if (!RegExp(r'^\d{16}$').hasMatch(number)) {
                  setState(() => _errors['number'] = 'Enter a valid 16-digit card number');
                  isValid = false;
                }

                if (expiry.isEmpty) {
                  setState(() => _errors['expiry'] = 'Please select a valid expiry date');
                  isValid = false;
                } else if (!RegExp(r'^(0[1-9]|1[0-2])\/\d{2}$').hasMatch(expiry)) {
                  setState(() => _errors['expiry'] = 'Expiry must be in MM/YY format');
                  isValid = false;
                } else {
                  final parts = expiry.split('/');
                  final month = int.tryParse(parts[0]) ?? 0;
                  final year = int.tryParse('20${parts[1]}') ?? 0;
                  if (_isPastDate(month, year)) {
                    setState(() => _errors['expiry'] = 'Card has expired');
                    isValid = false;
                  }
                }

                if (!RegExp(r'^\d{3,4}$').hasMatch(cvv)) {
                  setState(() => _errors['cvv'] = 'Enter a valid CVV');
                  isValid = false;
                }

                if (isValid) {
                  widget.onAdd({
                    'type': _selectedCardType,
                    'number': '**** **** **** ${number.substring(12)}',
                    'holder': name,
                    'expiry': expiry,
                    'isDefault': false,
                  });
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(vertical: 15),
                elevation: 0,
              ),
              child: Text('Add Card',
                  style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 15)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _input(
    TextEditingController ctrl,
    String hint,
    TextInputType type,
    String fieldKey,
  ) {
    final errorText = _errors[fieldKey];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: ctrl,
          keyboardType: type,
          onChanged: (val) {
            if (_errors[fieldKey] != null) {
              setState(() {
                _errors[fieldKey] = null;
              });
            }
          },
          style: GoogleFonts.poppins(fontSize: 14),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle:
                GoogleFonts.poppins(color: AppColors.grey, fontSize: 13),
            filled: true,
            fillColor: AppColors.lightGrey,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: errorText != null
                  ? const BorderSide(color: AppColors.primary, width: 1.5)
                  : BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: errorText != null
                  ? const BorderSide(color: AppColors.primary, width: 1.5)
                  : BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide:
                  const BorderSide(color: AppColors.primary, width: 1.5),
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            isDense: true,
          ),
        ),
        if (errorText != null) ...[
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.only(left: 4),
            child: Text(
              errorText,
              style: GoogleFonts.poppins(
                color: AppColors.primary,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

// ── Expiry Month/Year Bottom Sheet Picker ────────────────────────────────
class _MonthYearPickerSheet extends StatefulWidget {
  final int? initialMonth;
  final int? initialYear;

  const _MonthYearPickerSheet({this.initialMonth, this.initialYear});

  @override
  State<_MonthYearPickerSheet> createState() => _MonthYearPickerSheetState();
}

class _MonthYearPickerSheetState extends State<_MonthYearPickerSheet> {
  int? _month;
  int? _year;
  bool _showYears = false;

  @override
  void initState() {
    super.initState();
    _month = widget.initialMonth;
    _year = widget.initialYear;
    if (_month != null) {
      _showYears = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentYear = DateTime.now().year;
    final years = List.generate(16, (i) => currentYear + i);

    return Container(
      padding: EdgeInsets.fromLTRB(
          20, 16, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40, height: 4,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2)),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (_showYears)
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: AppColors.black, size: 20),
                    onPressed: () {
                      setState(() {
                        _showYears = false;
                      });
                    },
                  )
                else
                  const SizedBox(width: 40),
                Text(
                  _showYears ? 'Select Year' : 'Select Month',
                  style: GoogleFonts.poppins(
                      fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.black),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Text(
                    'Cancel',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.grey,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (!_showYears)
              SizedBox(
                height: 240,
                child: GridView.count(
                  shrinkWrap: true,
                  physics: const BouncingScrollPhysics(),
                  crossAxisCount: 3,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 2.0,
                  children: List.generate(12, (index) {
                    final m = index + 1;
                    final mStr = m.toString().padLeft(2, '0');
                    final isSelected = _month == m;

                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _month = m;
                          _showYears = true;
                        });
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.primary : AppColors.lightGrey,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Center(
                          child: Text(
                            mStr,
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: isSelected ? Colors.white : AppColors.darkGrey,
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              )
            else
              SizedBox(
                height: 240,
                child: GridView.count(
                  shrinkWrap: true,
                  physics: const BouncingScrollPhysics(),
                  crossAxisCount: 3,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 2.0,
                  children: List.generate(years.length, (index) {
                    final y = years[index];
                    final yStr = y.toString();
                    final isSelected = _year == y;

                    return GestureDetector(
                      onTap: () {
                        Navigator.pop(context, {
                          'month': _month!,
                          'year': y,
                        });
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.primary : AppColors.lightGrey,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Center(
                          child: Text(
                            yStr,
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: isSelected ? Colors.white : AppColors.darkGrey,
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}

