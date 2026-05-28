import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../theme/app_theme.dart';
import '../models/product.dart';
import '../services/firestore_service.dart';
import 'products_screen.dart';
import 'search_screen.dart';
import 'cart_screen.dart';
import 'profile_screen.dart';
import '../services/app_settings.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  final FirestoreService _firestoreService = FirestoreService();

  @override
  void initState() {
    super.initState();
    // Ensure user profile exists in Firestore
    _firestoreService.createUserProfileIfNeeded();
    
    // Listen to user profile changes and update settings
    _firestoreService.streamUserProfile().listen((data) {
      if (data != null && mounted) {
        AppSettings().loadFromProfile(data);
      }
    });
  }

  void _addToCart(Product product, String size) {
    _firestoreService.addToCart(product, size);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          ProductsScreen(
            onAddToCart: _addToCart,
            firestoreService: _firestoreService,
            // ✅ tapping profile avatar switches to profile tab
            onGoToProfile: () => setState(() => _currentIndex = 3),
          ),
          const SearchScreen(),
          CartScreen(
            firestoreService: _firestoreService,
          ),
          // ✅ pass isTab=true so back arrow switches to home tab instead of pop
          ProfileScreen(
            isTab: true,
            onBack: () => setState(() => _currentIndex = 0),
          ),
        ],
      ),
      bottomNavigationBar: StreamBuilder<List<Map<String, dynamic>>>(
        stream: _firestoreService.streamCart(),
        builder: (context, snapshot) {
          final cartCount = snapshot.data?.length ?? 0;
          return _BottomNav(
            currentIndex: _currentIndex,
            onTap: (i) => setState(() => _currentIndex = i),
            cartCount: cartCount,
          );
        },
      ),
    );
  }
}

// ── Bottom navigation bar ──────────────────────────────────
class _BottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final int cartCount;

  const _BottomNav(
      {required this.currentIndex,
      required this.onTap,
      required this.cartCount});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.primary,
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(22)),
        boxShadow: [
          BoxShadow(
              color: Colors.black26,
              blurRadius: 12,
              offset: Offset(0, -2))
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _btn(Icons.home_rounded, 0),
              _btn(Icons.search_rounded, 1),
              _cartBtn(),
              _btn(Icons.person_rounded, 3),
            ],
          ),
        ),
      ),
    );
  }

  Widget _btn(IconData icon, int index) {
    final active = currentIndex == index;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onTap(index),
      child: SizedBox(
        width: 64,
        height: 64,
        child: Icon(icon,
            color: active ? Colors.white : Colors.white60,
            size: 30),
      ),
    );
  }

  Widget _cartBtn() {
    final active = currentIndex == 2;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onTap(2),
      child: SizedBox(
        width: 64,
        height: 64,
        child: Stack(alignment: Alignment.center, children: [
          Icon(Icons.shopping_bag_rounded,
              color: active ? Colors.white : Colors.white60,
              size: 30),
          if (cartCount > 0)
            Positioned(
              top: 8,
              right: 4,
              child: Container(
                constraints: const BoxConstraints(
                    minWidth: 18, minHeight: 18),
                padding: const EdgeInsets.symmetric(
                    horizontal: 5, vertical: 1),
                decoration: BoxDecoration(
                    color: AppColors.darkBrown,
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(
                        color: AppColors.primary, width: 1.5)),
                child: Text(
                  cartCount > 99 ? '99+' : '$cartCount',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      height: 1.3),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
        ]),
      ),
    );
  }
}
