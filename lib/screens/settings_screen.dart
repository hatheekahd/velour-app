import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../services/app_settings.dart';
import '../services/auth_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'payment_details_screen.dart';
import 'welcome_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notifications = true;

  bool get _isDark => AppSettings().isDark;
  String get _language => AppSettings().language;
  String get _currency => AppSettings().currency;

  @override
  void initState() {
    super.initState();
    // Listen to changes to rebuild if settings change elsewhere
    AppSettings().addListener(_onSettingsChanged);
  }

  @override
  void dispose() {
    AppSettings().removeListener(_onSettingsChanged);
    super.dispose();
  }

  void _onSettingsChanged() {
    if (mounted) setState(() {});
  }

  // ── Data ───────────────────────────────────────────────
  static const List<Map<String, String>> _langData = [
    {'name': 'English',           'flag': '🇬🇧', 'native': 'English'},
    {'name': 'Sinhala',           'flag': '🇱🇰', 'native': 'සිංහල'},
    {'name': 'Tamil',             'flag': '🇱🇰', 'native': 'தமிழ்'},
  ];

  static const List<Map<String, String>> _currData = [
    {'code': 'LKR', 'name': 'Sri Lankan Rupee',  'symbol': 'Rs', 'flag': '🇱🇰'},
    {'code': 'USD', 'name': 'US Dollar',          'symbol': '\$', 'flag': '🇺🇸'},
    {'code': 'INR', 'name': 'Indian Rupee',       'symbol': '₹',  'flag': '🇮🇳'},
  ];

  String get _langFlag => _langData
      .firstWhere((l) => l['name'] == _language,
          orElse: () => _langData.first)['flag']!;

  String get _currFlag => _currData
      .firstWhere((c) => c['code'] == _currency,
          orElse: () => _currData.first)['flag']!;

  String get _currSymbol => _currData
      .firstWhere((c) => c['code'] == _currency,
          orElse: () => _currData.first)['symbol']!;

  // ── Language picker ─────────────────────────────────────
  void _openLanguagePicker() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _OptionSheet<Map<String, String>>(
        title: 'Select Language',
        subtitle: 'Choose your preferred language',
        icon: Icons.language_rounded,
        items: _langData,
        selectedValue: _language,
        matchKey: (item) => item['name']!,
        buildItem: (item, isSelected) => _LangTile(
          flag: item['flag']!,
          name: item['name']!,
          native: item['native']!,
          selected: isSelected,
        ),
        onSelect: (item) {
          AppSettings().setLanguage(item['name']!);
          Navigator.pop(context);
          _showConfirmSnack('Language set to ${item['name']}');
        },
      ),
    );
  }

  // ── Currency picker ─────────────────────────────────────
  void _openCurrencyPicker() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _OptionSheet<Map<String, String>>(
        title: 'Select Currency',
        subtitle: 'Choose your preferred currency',
        icon: Icons.currency_exchange_rounded,
        items: _currData,
        selectedValue: _currency,
        matchKey: (item) => item['code']!,
        buildItem: (item, isSelected) => _CurrTile(
          flag: item['flag']!,
          code: item['code']!,
          name: item['name']!,
          symbol: item['symbol']!,
          selected: isSelected,
        ),
        onSelect: (item) {
          AppSettings().setCurrency(item['code']!);
          Navigator.pop(context);
          _showConfirmSnack(
              'Currency set to ${item['code']} — ${item['name']}');
        },
      ),
    );
  }

  void _showConfirmSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Row(children: [
        const Icon(Icons.check_circle_outline,
            color: Colors.white, size: 18),
        const SizedBox(width: 8),
        Expanded(
            child: Text(msg,
                style: GoogleFonts.poppins(
                    color: Colors.white, fontSize: 13))),
      ]),
      backgroundColor: const Color(0xFF2E7D32),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10)),
      duration: const Duration(seconds: 2),
    ));
  }

  // ── Change password ─────────────────────────────────────
  void _showChangePassword() {
    final oldC = TextEditingController();
    final newC = TextEditingController();
    final conC = TextEditingController();
    bool obscOld = true, obscNew = true, obscCon = true;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20)),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.lock_reset_rounded,
                  color: AppColors.primary, size: 32),
              const SizedBox(height: 8),
              Text('Change Password',
                  style: GoogleFonts.poppins(
                      fontWeight: FontWeight.bold, fontSize: 17)),
              Text('Enter your current and new password.',
                  style: GoogleFonts.poppins(
                      color: AppColors.grey,
                      fontSize: 12,
                      fontWeight: FontWeight.normal)),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _pwdField('Current password', oldC, obscOld,
                  () => setS(() => obscOld = !obscOld)),
              const SizedBox(height: 12),
              _pwdField('New password (min 6)', newC, obscNew,
                  () => setS(() => obscNew = !obscNew)),
              const SizedBox(height: 12),
              _pwdField('Confirm new password', conC, obscCon,
                  () => setS(() => obscCon = !obscCon)),
            ],
          ),
          actionsPadding:
              const EdgeInsets.fromLTRB(16, 0, 16, 16),
          actions: [
            Row(children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(ctx),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(
                        color: Colors.grey.shade300),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                    padding:
                        const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: Text('Cancel',
                      style: GoogleFonts.poppins(
                          color: AppColors.grey, fontSize: 14)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
                  onPressed: () async {
                    if (newC.text.length < 6) {
                      _showErrorSnack('Password must be at least 6 characters');
                      return;
                    }
                    if (newC.text != conC.text) {
                      _showErrorSnack('Passwords do not match');
                      return;
                    }

                    try {
                      // Call AuthService to re-authenticate and update password
                      await AuthService().changePassword(
                        currentPassword: oldC.text,
                        newPassword: newC.text,
                      );
                      
                      if (ctx.mounted) {
                        Navigator.pop(ctx);
                        _showConfirmSnack('Password updated successfully');
                      }
                    } on FirebaseAuthException catch (e) {
                      _showErrorSnack(e.message ?? 'Authentication failed');
                    } catch (e) {
                      _showErrorSnack('An error occurred');
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).primaryColor,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                    padding:
                        const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: Text('Update',
                      style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 14)),
                ),
              ),
            ]),
          ],
        ),
      ),
    );
  }

  // ── Delete account ──────────────────────────────────────
  void _showDeleteAccount() {
    final pwdC = TextEditingController();
    bool obscPwd = true;
    bool isDeleting = false;
    final user = AuthService().currentUser;
    final isEmailUser = user?.providerData.any((p) => p.providerId == 'password') ?? false;
    final isGoogleUser = user?.providerData.any((p) => p.providerId == 'google.com') ?? false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20)),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.warning_amber_rounded,
                  color: AppColors.primary, size: 32),
              const SizedBox(height: 8),
              Text('Delete Account',
                  style: GoogleFonts.poppins(
                      fontWeight: FontWeight.bold, fontSize: 17)),
              const SizedBox(height: 4),
              Text(
                'This action is permanent. All your profile data, cart, order history, and saved cards will be completely deleted.',
                style: GoogleFonts.poppins(
                    color: AppColors.grey,
                    fontSize: 12,
                    fontWeight: FontWeight.normal),
              ),
            ],
          ),
          content: isDeleting
              ? const SizedBox(
                  height: 60,
                  child: Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  ),
                )
              : (isEmailUser
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Please enter your password to confirm account deletion.',
                          style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.w500),
                        ),
                        const SizedBox(height: 12),
                        _pwdField('Password', pwdC, obscPwd,
                            () => setS(() => obscPwd = !obscPwd)),
                      ],
                    )
                  : isGoogleUser
                      ? Text(
                          'You will be prompted to re-authenticate with Google to confirm deletion.',
                          style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.w500),
                        )
                      : null),
          actionsPadding:
              const EdgeInsets.fromLTRB(16, 0, 16, 16),
          actions: isDeleting
              ? null
              : [
                  Row(children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(ctx),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(
                              color: Colors.grey.shade300),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                          padding:
                              const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: Text('Cancel',
                            style: GoogleFonts.poppins(
                                color: AppColors.grey, fontSize: 14)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          if (isEmailUser && pwdC.text.isEmpty) {
                            _showErrorSnack('Password is required');
                            return;
                          }

                          final navigator = Navigator.of(context);
                          final dialogNavigator = Navigator.of(ctx);

                          setS(() => isDeleting = true);

                          try {
                            if (isGoogleUser) {
                              // Re-authenticate Google user
                              await AuthService().reauthenticateWithGoogle();
                            }

                            // Delete account (re-authenticates email user automatically if password provided)
                            await AuthService().deleteAccount(
                              password: isEmailUser ? pwdC.text : null,
                            );

                            dialogNavigator.pop(); // Close dialog
                            navigator.pushAndRemoveUntil(
                              MaterialPageRoute(
                                  builder: (_) => const WelcomeScreen()),
                              (_) => false,
                            );
                          } on FirebaseAuthException catch (e) {
                            setS(() => isDeleting = false);
                            _showErrorSnack(e.message ?? 'Authentication failed');
                          } catch (e) {
                            setS(() => isDeleting = false);
                            _showErrorSnack('An error occurred');
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                          padding:
                              const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: Text('Delete',
                            style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 14)),
                      ),
                    ),
                  ]),
                ],
        ),
      ),
    );
  }

  void _showErrorSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg, style: GoogleFonts.poppins(color: Colors.white, fontSize: 13)),
      backgroundColor: Colors.red.shade700,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ));
  }

  Widget _pwdField(String label, TextEditingController ctrl,
      bool obscure, VoidCallback onToggle) {
    return TextField(
      controller: ctrl,
      obscureText: obscure,
      style: GoogleFonts.poppins(fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        labelStyle:
            GoogleFonts.poppins(fontSize: 12, color: AppColors.grey),
        prefixIcon: const Icon(Icons.lock_outline,
            color: AppColors.grey, size: 18),
        suffixIcon: IconButton(
          icon: Icon(
              obscure
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
              color: AppColors.grey,
              size: 18),
          onPressed: onToggle,
        ),
        filled: true,
        fillColor: AppColors.lightGrey,
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide:
              const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        isDense: true,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      ),
    );
  }

  // ── Build ───────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.appBarTheme.backgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, size: 24,
              color: theme.iconTheme.color),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Settings',
            style: GoogleFonts.poppins(
                color: theme.textTheme.titleLarge?.color,
                fontWeight: FontWeight.bold,
                fontSize: 18)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          // ── ACCOUNT ────────────────────────────────
          _section('ACCOUNT', theme),
          _tile(
            icon: Icons.person_outline_rounded,
            label: 'Edit Profile',
            trailing: _chevron(theme),
            onTap: () => Navigator.pop(context),
            theme: theme,
          ),
          _tile(
            icon: Icons.lock_outline_rounded,
            label: 'Change Password',
            trailing: _chevron(theme),
            onTap: _showChangePassword,
            theme: theme,
          ),
          _tile(
            icon: Icons.credit_card_rounded,
            label: 'Payment Methods',
            trailing: _chevron(theme),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const PaymentDetailsScreen()),
            ),
            theme: theme,
          ),
          _tile(
            icon: Icons.person_remove_outlined,
            label: 'Delete Account',
            trailing: _chevron(theme),
            onTap: _showDeleteAccount,
            isLast: true,
            theme: theme,
          ),
          const SizedBox(height: 20),

          // ── PREFERENCES ────────────────────────────
          _section('PREFERENCES', theme),
          _tile(
            icon: Icons.notifications_outlined,
            label: 'Push Notifications',
            trailing: CupertinoSwitch(
              value: _notifications,
              activeColor: AppColors.primary,
              onChanged: (v) => setState(() => _notifications = v),
            ),
            onTap: () =>
                setState(() => _notifications = !_notifications),
            theme: theme,
          ),
          _tile(
            icon: Icons.language_rounded,
            label: 'Language',
            trailing: _trailingText(_language, theme),
            onTap: _openLanguagePicker,
            theme: theme,
          ),
          _tile(
            icon: Icons.currency_exchange_rounded,
            label: 'Currency',
            trailing: _trailingText(_currency, theme),
            onTap: _openCurrencyPicker,
            theme: theme,
          ),
          _tile(
            icon: Icons.palette_outlined,
            label: 'Theme',
            trailing: _ThemeToggle(
              isDark: _isDark,
              onChange: (v) => AppSettings().setTheme(v),
            ),
            onTap: () {},
            isLast: true,
            theme: theme,
          ),
        ],
      ),
    );
  }

  Widget _section(String t, ThemeData theme) => Padding(
        padding: const EdgeInsets.only(bottom: 8, left: 4),
        child: Text(t,
            style: GoogleFonts.poppins(
                color: theme.brightness == Brightness.dark ? Colors.white54 : AppColors.grey,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2)),
      );

  Widget _chevron(ThemeData theme) =>
      Icon(Icons.chevron_right, color: theme.brightness == Brightness.dark ? Colors.white54 : AppColors.grey, size: 20);

  Widget _trailingText(String value, ThemeData theme) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(value,
              style: GoogleFonts.poppins(
                  color: theme.brightness == Brightness.dark ? Colors.white54 : AppColors.grey,
                  fontSize: 13,
                  fontWeight: FontWeight.w400)),
          const SizedBox(width: 4),
          _chevron(theme),
        ],
      );

  Widget _tile({
    required IconData icon,
    required String label,
    required Widget trailing,
    required VoidCallback onTap,
    bool isLast = false,
    required ThemeData theme,
  }) {
    final isDark = theme.brightness == Brightness.dark;
    
    return Material(
      color: theme.colorScheme.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        splashColor: theme.primaryColor.withOpacity(0.05),
        child: Container(
          margin: EdgeInsets.only(bottom: isLast ? 0 : 1),
          padding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
          decoration: BoxDecoration(
            border: isLast
                ? null
                : Border(
                    bottom: BorderSide(
                        color: isDark ? const Color(0xFF333333) : const Color(0xFFEEEEEE), width: 1)),
          ),
          child: Row(children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: theme.primaryColor.withOpacity(0.08),
                borderRadius: BorderRadius.circular(10),
              ),
              child:
                  Icon(icon, color: theme.primaryColor, size: 18),
            ),
            const SizedBox(width: 14),
            Expanded(
                child: Text(label,
                    style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: theme.textTheme.bodyLarge?.color,
                        fontWeight: FontWeight.w500))),
            trailing,
          ]),
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════
// Generic Option Bottom Sheet
// ════════════════════════════════════════════════════════════
class _OptionSheet<T> extends StatefulWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final List<T> items;
  final String selectedValue;
  final String Function(T) matchKey;
  final Widget Function(T item, bool isSelected) buildItem;
  final void Function(T) onSelect;

  const _OptionSheet({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.items,
    required this.selectedValue,
    required this.matchKey,
    required this.buildItem,
    required this.onSelect,
  });

  @override
  State<_OptionSheet<T>> createState() => _OptionSheetState<T>();
}

class _OptionSheetState<T> extends State<_OptionSheet<T>> {
  final _searchCtrl = TextEditingController();
  List<T> _filtered = [];

  @override
  void initState() {
    super.initState();
    _filtered = widget.items;
    _searchCtrl.addListener(() {
      final q = _searchCtrl.text.toLowerCase();
      setState(() {
        _filtered = widget.items
            .where((i) =>
                widget.matchKey(i).toLowerCase().contains(q))
            .toList();
      });
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final maxH = MediaQuery.of(context).size.height * 0.78;

    return Container(
      constraints: BoxConstraints(maxHeight: maxH),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Handle ──────────────────────────────────
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2)),
          ),

          // ── Header ──────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: Row(children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(widget.icon,
                    color: AppColors.primary, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.title,
                        style: GoogleFonts.poppins(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: AppColors.black)),
                    Text(widget.subtitle,
                        style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: AppColors.grey)),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close,
                    color: AppColors.grey, size: 22),
                onPressed: () => Navigator.pop(context),
              ),
            ]),
          ),

          // ── Search bar ───────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: Container(
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.lightGrey,
                borderRadius: BorderRadius.circular(12),
              ),
              child: TextField(
                controller: _searchCtrl,
                style:
                    GoogleFonts.poppins(fontSize: 13),
                decoration: InputDecoration(
                  hintText: 'Search...',
                  hintStyle: GoogleFonts.poppins(
                      color: AppColors.grey, fontSize: 13),
                  prefixIcon: const Icon(Icons.search,
                      color: AppColors.grey, size: 18),
                  border: InputBorder.none,
                  contentPadding:
                      const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ),

          const Divider(height: 1),

          // ── Options list ─────────────────────────────
          Flexible(
            child: _filtered.isEmpty
                ? Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.search_off,
                            color: AppColors.grey, size: 40),
                        const SizedBox(height: 8),
                        Text('No results found',
                            style: GoogleFonts.poppins(
                                color: AppColors.grey,
                                fontSize: 14)),
                      ],
                    ),
                  )
                : ListView.separated(
                    shrinkWrap: true,
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    itemCount: _filtered.length,
                    separatorBuilder: (_, __) => const Divider(
                        height: 1, indent: 20, endIndent: 20),
                    itemBuilder: (_, i) {
                      final item = _filtered[i];
                      final isSel = widget.matchKey(item) ==
                          widget.selectedValue;
                      return InkWell(
                        onTap: () => widget.onSelect(item),
                        child: widget.buildItem(item, isSel),
                      );
                    },
                  ),
          ),
          SizedBox(
              height:
                  MediaQuery.of(context).padding.bottom + 8),
        ],
      ),
    );
  }
}

// ── Language tile ──────────────────────────────────────────
class _LangTile extends StatelessWidget {
  final String flag, name, native;
  final bool selected;

  const _LangTile({
    required this.flag,
    required this.name,
    required this.native,
    required this.selected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
          const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
      color: selected
          ? AppColors.primary.withOpacity(0.05)
          : Colors.transparent,
      child: Row(children: [
        Text(flag, style: const TextStyle(fontSize: 26)),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name,
                  style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: selected
                          ? FontWeight.w600
                          : FontWeight.normal,
                      color: selected
                          ? AppColors.primary
                          : AppColors.black)),
              Text(native,
                  style: GoogleFonts.poppins(
                      fontSize: 12, color: AppColors.grey)),
            ],
          ),
        ),
        if (selected)
          Container(
            width: 24,
            height: 24,
            decoration: const BoxDecoration(
                color: AppColors.primary, shape: BoxShape.circle),
            child: const Icon(Icons.check,
                color: Colors.white, size: 14),
          ),
      ]),
    );
  }
}

// ── Currency tile ──────────────────────────────────────────
class _CurrTile extends StatelessWidget {
  final String flag, code, name, symbol;
  final bool selected;

  const _CurrTile({
    required this.flag,
    required this.code,
    required this.name,
    required this.symbol,
    required this.selected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
          const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
      color: selected
          ? AppColors.primary.withOpacity(0.05)
          : Colors.transparent,
      child: Row(children: [
        Text(flag, style: const TextStyle(fontSize: 26)),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('$code — $name',
                  style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: selected
                          ? FontWeight.w600
                          : FontWeight.normal,
                      color: selected
                          ? AppColors.primary
                          : AppColors.black)),
              Text(symbol,
                  style: GoogleFonts.poppins(
                      fontSize: 12, color: AppColors.grey)),
            ],
          ),
        ),
        if (selected)
          Container(
            width: 24,
            height: 24,
            decoration: const BoxDecoration(
                color: AppColors.primary, shape: BoxShape.circle),
            child: const Icon(Icons.check,
                color: Colors.white, size: 14),
          ),
      ]),
    );
  }
}

// ── Theme toggle ────────────────────────────────────────────
class _ThemeToggle extends StatelessWidget {
  final bool isDark;
  final ValueChanged<bool> onChange;

  const _ThemeToggle(
      {required this.isDark, required this.onChange});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 32,
      decoration: BoxDecoration(
          color: AppColors.lightGrey,
          borderRadius: BorderRadius.circular(18)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        _btn('LIGHT', !isDark, () => onChange(false)),
        _btn('DARK', isDark, () => onChange(true)),
      ]),
    );
  }

  Widget _btn(String label, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(
            horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: active
              ? (label == 'LIGHT'
                  ? AppColors.primary
                  : AppColors.darkBrown)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Text(label,
            style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: active ? Colors.white : AppColors.grey)),
      ),
    );
  }
}
