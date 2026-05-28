import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../models/product.dart';
import '../widgets/product_image.dart';
import '../services/firestore_service.dart';
import '../services/app_settings.dart';
import 'product_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _ctrl = TextEditingController();
  final FocusNode _focus = FocusNode();
  String _query = '';
  final FirestoreService _firestoreService = FirestoreService();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) FocusScope.of(context).requestFocus(_focus);
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _clear() {
    _ctrl.clear();
    setState(() => _query = '');
    FocusScope.of(context).requestFocus(_focus);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final canPop = Navigator.canPop(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Column(children: [
          // ── App bar ───────────────────────────────────
          Container(
            color: theme.scaffoldBackgroundColor,
            padding: const EdgeInsets.fromLTRB(4, 8, 16, 12),
            child: Row(children: [
              if (canPop)
                IconButton(
                  icon: Icon(Icons.arrow_back, color: theme.iconTheme.color, size: 24),
                  onPressed: () => Navigator.pop(context),
                )
              else
                const SizedBox(width: 16),
              Expanded(
                child: Center(
                  child: Text('VELOUR',
                      style: GoogleFonts.playfairDisplay(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: theme.textTheme.titleLarge?.color)),
                ),
              ),
              if (canPop)
                const SizedBox(width: 48)
              else
                const SizedBox(width: 16),
            ]),
          ),

          // ── Search bar ────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              controller: _ctrl,
              focusNode: _focus,
              autofocus: true,
              textInputAction: TextInputAction.search,
              onChanged: (v) => setState(() => _query = v),
              style: GoogleFonts.poppins(
                  fontSize: 15, fontWeight: FontWeight.w500, color: theme.textTheme.bodyLarge?.color),
              decoration: InputDecoration(
                hintText: 'Search products...',
                hintStyle: GoogleFonts.poppins(
                    color: isDark ? Colors.white54 : AppColors.grey, fontSize: 14),
                prefixIcon: Icon(Icons.search,
                    color: isDark ? Colors.white70 : AppColors.darkGrey, size: 22),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        icon: Icon(Icons.close, color: isDark ? Colors.white70 : AppColors.darkGrey, size: 20),
                        onPressed: _clear,
                      )
                    : null,
                filled: true,
                fillColor: isDark ? const Color(0xFF1E1E1E) : const Color(0xFFF5F5F5),
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // ── Results ───────────────────────────────────
          Expanded(
            child: _query.trim().isEmpty
                ? const SizedBox.shrink()
                : StreamBuilder<List<Product>>(
                    stream: _firestoreService.streamProducts(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator(color: AppColors.primary));
                      }
                      
                      final allProducts = snapshot.data ?? [];
                      final q = _query.trim().toLowerCase();
                      final results = allProducts.where((p) =>
                          p.name.toLowerCase().contains(q) ||
                          p.category.toLowerCase().contains(q) ||
                          p.description.toLowerCase().contains(q)
                      ).toList();

                      if (results.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.search_off_rounded,
                                  size: 64, color: isDark ? Colors.white24 : AppColors.lightGrey),
                              const SizedBox(height: 16),
                              Text('No results found',
                                  style: GoogleFonts.poppins(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: isDark ? Colors.white70 : AppColors.darkGrey)),
                              const SizedBox(height: 6),
                              Text('Try adjusting your search terms',
                                  style: GoogleFonts.poppins(
                                      fontSize: 13, color: isDark ? Colors.white54 : AppColors.grey)),
                            ],
                          ),
                        );
                      }

                      return ListView.separated(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        itemCount: results.length,
                        separatorBuilder: (_, __) => Divider(
                            height: 1, color: isDark ? const Color(0xFF333333) : const Color(0xFFEEEEEE)),
                        itemBuilder: (context, i) {
                          final p = results[i];
                          return InkWell(
                            onTap: () {
                              _focus.unfocus();
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => ProductDetailScreen(
                                          product: p,
                                          onAddToCart: (prod, size) {
                                            _firestoreService.addToCart(
                                                prod, size);
                                          },
                                        )),
                              );
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 12),
                              child: Row(children: [
                                Container(
                                  width: 60,
                                  height: 60,
                                  decoration: BoxDecoration(
                                    color: isDark ? const Color(0xFF2A2A2A) : AppColors.lightGrey,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: ProductImage(
                                      product: p,
                                      height: 60,
                                      borderRadius: BorderRadius.circular(10)),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(p.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: GoogleFonts.poppins(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                              color: theme.textTheme.bodyLarge?.color)),
                                      const SizedBox(height: 4),
                                      Text(p.category,
                                          style: GoogleFonts.poppins(
                                              fontSize: 12, color: isDark ? Colors.white54 : AppColors.grey)),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Text(AppSettings().formatPrice(p.price),
                                    style: GoogleFonts.poppins(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.primary)),
                              ]),
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),
        ]),
      ),
    );
  }
}
