import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../theme/app_theme.dart';
import '../services/firestore_service.dart';
import 'dart:convert';
import 'package:image_picker/image_picker.dart';
import 'settings_screen.dart';
import 'welcome_screen.dart';
import 'payment_details_screen.dart';
import 'order_history_screen.dart';
import 'add_address_screen.dart';

class ProfileScreen extends StatefulWidget {
  final bool isTab;
  final VoidCallback? onBack;
  const ProfileScreen({super.key, this.isTab = false, this.onBack});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isEditing = false;
  bool _profileLoaded = false;
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();

  final FirestoreService _firestoreService = FirestoreService();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  void _back() {
    if (Navigator.canPop(context)) Navigator.pop(context);
    else if (widget.onBack != null) widget.onBack!();
  }

  void _saveProfile() async {
    await _firestoreService.updateUserProfile(
      name: _nameCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      address: _addressCtrl.text.trim(),
    );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Profile saved!',
            style: GoogleFonts.poppins(
                color: Colors.white, fontSize: 13)),
        backgroundColor: AppColors.primary,
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10)),
      ));
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
    
    if (pickedFile != null) {
      final bytes = await pickedFile.readAsBytes();
      final base64String = base64Encode(bytes);
      await _firestoreService.updateProfilePhoto(base64String);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Profile photo updated', style: GoogleFonts.poppins(color: Colors.white, fontSize: 13)),
          backgroundColor: AppColors.primary,
          behavior: SnackBarBehavior.floating,
        ));
      }
    }
  }

  void _showPhotoOptions(String? profilePhoto) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
      builder: (context) {
        final hasPhoto = profilePhoto != null && profilePhoto.isNotEmpty;
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library_outlined, color: AppColors.primary),
                title: Text(
                  'Change Photo',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: isDark ? Colors.white : AppColors.black,
                  ),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage();
                },
              ),
              if (hasPhoto)
                ListTile(
                  leading: const Icon(Icons.delete_outline, color: AppColors.primary),
                  title: Text(
                    'Remove Photo',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.primary,
                    ),
                  ),
                  onTap: () async {
                    Navigator.pop(context);
                    await _firestoreService.removeProfilePhoto();
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Profile photo removed',
                            style: GoogleFonts.poppins(color: Colors.white, fontSize: 13),
                          ),
                          backgroundColor: AppColors.primary,
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    }
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: StreamBuilder<Map<String, dynamic>?>(
        stream: _firestoreService.streamUserProfile(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting &&
              !_profileLoaded) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }

          // Populate controllers only once when data first arrives
          if (snapshot.hasData && snapshot.data != null && !_profileLoaded) {
            final data = snapshot.data!;
            _nameCtrl.text = data['name'] as String? ?? '';
            _emailCtrl.text = data['email'] as String? ?? '';
            _addressCtrl.text = data['address'] as String? ?? '';
            _profileLoaded = true;
          }

          final String? profilePhoto = snapshot.data?['profilePhoto'];

          return Column(children: [
            // ── Red header + avatar ──────────────────────────
            Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.bottomCenter,
              children: [
                Container(
                  width: double.infinity,
                  color: theme.primaryColor,
                  child: SafeArea(
                    bottom: false,
                    child: SizedBox(
                      height: 120,
                      child: Padding(
                        padding:
                            const EdgeInsets.symmetric(horizontal: 4),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.arrow_back,
                                  color: Colors.white, size: 24),
                              onPressed: _back,
                            ),
                            IconButton(
                              icon: const Icon(Icons.settings,
                                  color: Colors.white, size: 24),
                              onPressed: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) =>
                                          const SettingsScreen())),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: -64,
                  child: Stack(children: [
                    Container(
                      width: 128,
                      height: 128,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                        border:
                            Border.all(color: theme.scaffoldBackgroundColor, width: 3.5),
                        boxShadow: [
                          BoxShadow(
                              color: Colors.black.withOpacity(0.22),
                              blurRadius: 16,
                              offset: const Offset(0, 5)),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20.5),
                        child: profilePhoto != null && profilePhoto.isNotEmpty
                            ? Image.memory(
                                base64Decode(profilePhoto),
                                fit: BoxFit.cover,
                                filterQuality: FilterQuality.high,
                                errorBuilder: (_, __, ___) => Container(
                                  color: isDark ? const Color(0xFF2A2A2A) : AppColors.lightGrey,
                                  child: Icon(Icons.person,
                                      size: 64, color: isDark ? Colors.white54 : AppColors.grey),
                                ),
                              )
                            : Container(
                                color: isDark ? const Color(0xFF2A2A2A) : AppColors.lightGrey,
                                child: Icon(Icons.person,
                                    size: 64, color: isDark ? Colors.white54 : AppColors.grey),
                              ),
                      ),
                    ),
                    if (_isEditing)
                      Positioned.fill(
                        child: GestureDetector(
                          onTap: () => _showPhotoOptions(profilePhoto),
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.4),
                              borderRadius: BorderRadius.circular(20.5),
                            ),
                            child: const Icon(
                                Icons.camera_alt_outlined,
                                color: Colors.white,
                                size: 36),
                          ),
                        ),
                      ),
                  ]),
                ),
              ],
            ),

            const SizedBox(height: 80),

            // ── Edit / Save button ───────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Align(
                alignment: Alignment.centerRight,
                child: GestureDetector(
                  onTap: () {
                    final was = _isEditing;
                    setState(() => _isEditing = !_isEditing);
                    if (was) {
                      _saveProfile();
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: _isEditing
                          ? theme.primaryColor
                          : theme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: _isEditing ? Colors.transparent : theme.dividerColor),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _isEditing ? Icons.check : Icons.edit,
                          size: 14,
                          color: _isEditing
                              ? Colors.white
                              : theme.textTheme.bodyMedium?.color,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          _isEditing ? 'Save' : 'Edit Profile',
                          style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: _isEditing
                                  ? Colors.white
                                  : theme.textTheme.bodyMedium?.color),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // ── Form fields ──────────────────────────────────
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _field(
                        label: 'Name',
                        ctrl: _nameCtrl,
                        enabled: _isEditing,
                        icon: Icons.person_outline,
                        theme: theme),
                    const SizedBox(height: 12),
                    _field(
                        label: 'Email',
                        ctrl: _emailCtrl,
                        enabled: _isEditing,
                        icon: Icons.email_outlined,
                        keyboard: TextInputType.emailAddress,
                        theme: theme),
                    const SizedBox(height: 12),

                    // ── Delivery Address Card ──────────────────
                    Text('Delivery Address',
                        style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: isDark ? Colors.white54 : AppColors.grey)),
                    const SizedBox(height: 6),
                    Builder(
                      builder: (context) {
                        final deliveryAddr = snapshot.data?['deliveryAddress'] as Map<String, dynamic>?;
                        final hasAddress = deliveryAddr != null && deliveryAddr.isNotEmpty;

                        return GestureDetector(
                          onTap: () async {
                            await Navigator.push<bool>(
                              context,
                              MaterialPageRoute(
                                builder: (_) => AddAddressScreen(initialData: deliveryAddr),
                              ),
                            );
                            // Stream auto-refreshes
                          },
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: isDark ? const Color(0xFF333333) : AppColors.inputBorder,
                              ),
                            ),
                            child: hasAddress
                                ? Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Icon(Icons.location_on,
                                          size: 18,
                                          color: isDark ? Colors.white54 : AppColors.primary),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              deliveryAddr['name'] ?? '',
                                              style: GoogleFonts.poppins(
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w600,
                                                  color: isDark ? Colors.white : AppColors.black),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              deliveryAddr['phone'] ?? '',
                                              style: GoogleFonts.poppins(
                                                  fontSize: 12,
                                                  color: isDark ? Colors.white54 : AppColors.grey),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              '${deliveryAddr['address'] ?? ''}, ${deliveryAddr['city'] ?? ''}, ${deliveryAddr['postalCode'] ?? ''}',
                                              style: GoogleFonts.poppins(
                                                  fontSize: 12,
                                                  color: isDark ? Colors.white70 : AppColors.darkGrey),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Icon(Icons.edit_outlined,
                                          size: 16,
                                          color: isDark ? Colors.white54 : AppColors.grey),
                                    ],
                                  )
                                : Row(
                                    children: [
                                      Icon(Icons.location_on_outlined,
                                          size: 18,
                                          color: isDark ? Colors.white54 : AppColors.grey),
                                      const SizedBox(width: 10),
                                      Text('Add delivery address',
                                          style: GoogleFonts.poppins(
                                              fontSize: 13,
                                              color: isDark ? Colors.white54 : AppColors.grey)),
                                      const Spacer(),
                                      Icon(Icons.chevron_right,
                                          size: 18,
                                          color: isDark ? Colors.white54 : AppColors.grey),
                                    ],
                                  ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 20),

                    // ── Navigation rows ──────────────────────
                    // ✅ Payment Details → PaymentDetailsScreen
                    _navRow(
                      'Payment Details',
                      Icons.credit_card_outlined,
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) =>
                                const PaymentDetailsScreen()),
                      ),
                      theme,
                    ),
                    // ✅ Order History → OrderHistoryScreen
                    _navRow(
                      'Order History',
                      Icons.receipt_long_outlined,
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) =>
                                const OrderHistoryScreen()),
                      ),
                      theme,
                    ),
                    const SizedBox(height: 24),

                    OutlinedButton.icon(
                      onPressed: () => _confirmLogout(context),
                      icon: const Icon(Icons.logout,
                          color: AppColors.primary, size: 18),
                      label: Text('Log out',
                          style: GoogleFonts.poppins(
                              color: theme.primaryColor,
                              fontWeight: FontWeight.w600,
                              fontSize: 14)),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 22, vertical: 12),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(28)),
                        side: BorderSide(
                            color: theme.primaryColor, width: 1.5),
                      ),
                    ),
                    const SizedBox(height: 28),
                  ],
                ),
              ),
            ),
          ]);
        },
      ),
    );
  }

  Widget _field({
    required String label,
    required TextEditingController ctrl,
    required bool enabled,
    IconData? icon,
    TextInputType? keyboard,
    int maxLines = 1,
    required ThemeData theme,
  }) {
    final isDark = theme.brightness == Brightness.dark;
    final borderColor = isDark ? const Color(0xFF333333) : AppColors.inputBorder;
    final fillColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      decoration: BoxDecoration(
        border: Border.all(
            color:
                enabled ? theme.primaryColor : borderColor,
            width: enabled ? 1.6 : 1),
        borderRadius: BorderRadius.circular(10),
        color: enabled
            ? theme.primaryColor.withOpacity(0.015)
            : fillColor,
      ),
      child: TextField(
        controller: ctrl,
        enabled: enabled,
        maxLines: maxLines,
        keyboardType: keyboard,
        style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: theme.textTheme.bodyLarge?.color),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: GoogleFonts.poppins(
              fontSize: 12,
              color:
                  enabled ? theme.primaryColor : (isDark ? Colors.white54 : AppColors.grey)),
          prefixIcon: icon != null
              ? Icon(icon,
                  size: 18,
                  color: enabled
                      ? theme.primaryColor
                      : (isDark ? Colors.white54 : AppColors.grey))
              : null,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          disabledBorder: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
              horizontal: 14, vertical: 13),
        ),
      ),
    );
  }

  Widget _navRow(
      String label, IconData icon, VoidCallback onTap, ThemeData theme) {
    final isDark = theme.brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 15),
        decoration: BoxDecoration(
            border: Border(
                bottom:
                    BorderSide(color: isDark ? const Color(0xFF333333) : AppColors.inputBorder))),
        child: Row(children: [
          Icon(icon, size: 18, color: isDark ? Colors.white54 : AppColors.grey),
          const SizedBox(width: 12),
          Expanded(
              child: Text(label,
                  style: GoogleFonts.poppins(
                      fontSize: 14, color: isDark ? Colors.white70 : AppColors.darkGrey))),
          Icon(Icons.chevron_right,
              color: isDark ? Colors.white54 : AppColors.grey, size: 20),
        ]),
      ),
    );
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18)),
        title: Text('Log out',
            style: GoogleFonts.poppins(
                fontWeight: FontWeight.bold, fontSize: 16)),
        content: Text('Are you sure you want to log out?',
            style: GoogleFonts.poppins(
                fontSize: 13, color: AppColors.darkGrey)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel',
                style: GoogleFonts.poppins(
                    color: AppColors.grey, fontSize: 13)),
          ),
          ElevatedButton(
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              if (context.mounted) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const WelcomeScreen()),
                  (_) => false,
                );
              }
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8))),
            child: Text('Log out',
                style: GoogleFonts.poppins(
                    color: Colors.white, fontSize: 13)),
          ),
        ],
      ),
    );
  }
}
