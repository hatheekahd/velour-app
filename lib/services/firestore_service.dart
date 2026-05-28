import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/product.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ── Current user ID helper ──────────────────────────────────
  String get _uid => FirebaseAuth.instance.currentUser!.uid;

  // ══════════════════════════════════════════════════════════════
  //  PRODUCTS
  // ══════════════════════════════════════════════════════════════

  /// Stream all products from the 'products' collection.
  Stream<List<Product>> streamProducts() {
    return _db.collection('products').snapshots().map((snap) =>
        snap.docs.map((doc) => Product.fromMap(doc.data())).toList());
  }

  // ══════════════════════════════════════════════════════════════
  //  CART  (per-user sub-collection: users/{uid}/cart)
  // ══════════════════════════════════════════════════════════════

  CollectionReference<Map<String, dynamic>> get _cartRef =>
      _db.collection('users').doc(_uid).collection('cart');

  /// Stream the current user's cart items in real time.
  Stream<List<Map<String, dynamic>>> streamCart() {
    return _cartRef.snapshots().map((snap) =>
        snap.docs.map((doc) => {'docId': doc.id, ...doc.data()}).toList());
  }

  /// Add a product to the cart (or increment quantity if already present).
  Future<void> addToCart(Product product, String size) async {
    // Check if the same product + size already exists
    final existing = await _cartRef
        .where('productId', isEqualTo: product.id)
        .where('selectedSize', isEqualTo: size)
        .get();

    if (existing.docs.isNotEmpty) {
      // Increment quantity
      final doc = existing.docs.first;
      await doc.reference.update({
        'quantity': (doc.data()['quantity'] as int) + 1,
      });
    } else {
      await _cartRef.add({
        'productId': product.id,
        'name': product.name,
        'price': product.price,
        'imageAsset': product.imageAsset,
        'selectedSize': size,
        'quantity': 1,
        'addedAt': FieldValue.serverTimestamp(),
      });
    }
  }

  /// Remove a cart item by its Firestore document ID.
  Future<void> removeFromCart(String docId) async {
    await _cartRef.doc(docId).delete();
  }

  /// Increment cart item quantity.
  Future<void> incrementCartItem(String docId) async {
    await _cartRef.doc(docId).update({
      'quantity': FieldValue.increment(1),
    });
  }

  /// Decrement cart item quantity (removes if quantity reaches 0).
  Future<void> decrementCartItem(String docId, int currentQty) async {
    if (currentQty <= 1) {
      await _cartRef.doc(docId).delete();
    } else {
      await _cartRef.doc(docId).update({
        'quantity': FieldValue.increment(-1),
      });
    }
  }

  /// Clear the entire cart (used after successful checkout).
  Future<void> clearCart() async {
    final snap = await _cartRef.get();
    for (final doc in snap.docs) {
      await doc.reference.delete();
    }
  }

  // ══════════════════════════════════════════════════════════════
  //  ORDERS  (per-user sub-collection: users/{uid}/orders)
  // ══════════════════════════════════════════════════════════════

  CollectionReference<Map<String, dynamic>> get _ordersRef =>
      _db.collection('users').doc(_uid).collection('orders');

  /// Place an order from the current cart items.
  Future<void> placeOrder({
    required List<Map<String, dynamic>> cartItems,
    required double subtotal,
    required double deliveryFee,
    required double total,
    Map<String, dynamic>? deliveryAddress,
    String? cardLast4,
    String? cardType,
  }) async {
    await _ordersRef.add({
      'items': cartItems.map((item) => {
        'productId': item['productId'],
        'name': item['name'],
        'price': item['price'],
        'imageAsset': item['imageAsset'],
        'selectedSize': item['selectedSize'],
        'quantity': item['quantity'],
      }).toList(),
      'subtotal': subtotal,
      'deliveryFee': deliveryFee,
      'total': total,
      if (deliveryAddress != null) 'deliveryAddress': deliveryAddress,
      if (cardLast4 != null) 'cardLast4': cardLast4,
      if (cardType != null) 'cardType': cardType,
      'status': 'Processing',
      'createdAt': FieldValue.serverTimestamp(),
    });

    // Clear the cart after placing order
    await clearCart();
  }

  /// Stream the current user's orders (most recent first).
  Stream<List<Map<String, dynamic>>> streamOrders() {
    return _ordersRef
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((doc) {
              final data = doc.data();
              data['docId'] = doc.id;
              return data;
            }).toList());
  }

  /// Cancel an existing order by its document ID.
  Future<void> cancelOrder(String docId) async {
    await _ordersRef.doc(docId).update({
      'status': 'Cancelled',
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Remove a specific item from an order.
  Future<void> removeOrderItem(String docId, List<dynamic> currentItems, Map<String, dynamic> itemToRemove, double currentDeliveryFee) async {
    final newItems = List<Map<String, dynamic>>.from(currentItems);
    
    // Find and remove the first matching item
    final index = newItems.indexWhere((item) => 
        item['productId'] == itemToRemove['productId'] && 
        item['selectedSize'] == itemToRemove['selectedSize']);
        
    if (index != -1) {
      newItems.removeAt(index);
    }

    if (newItems.isEmpty) {
      // If no items left, cancel the order entirely
      await cancelOrder(docId);
    } else {
      // Recalculate totals
      double subtotal = 0;
      for (var item in newItems) {
        final price = (item['price'] as num?)?.toDouble() ?? 0;
        final qty = item['quantity'] as int? ?? 1;
        subtotal += price * qty;
      }
      final total = subtotal + currentDeliveryFee;

      await _ordersRef.doc(docId).update({
        'items': newItems,
        'subtotal': subtotal,
        'total': total,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
  }

  // ══════════════════════════════════════════════════════════════
  //  USER PROFILE
  // ══════════════════════════════════════════════════════════════

  /// Get the user profile document reference.
  DocumentReference<Map<String, dynamic>> get _userDoc =>
      _db.collection('users').doc(_uid);

  /// Stream the current user's profile data.
  Stream<Map<String, dynamic>?> streamUserProfile() {
    return _userDoc.snapshots().map((snap) => snap.data());
  }

  /// Save / update the user profile.
  Future<void> updateUserProfile({
    required String name,
    required String email,
    required String address,
  }) async {
    await _userDoc.set({
      'name': name,
      'email': email,
      'address': address,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  /// Update the user's delivery address.
  Future<void> updateDeliveryAddress(Map<String, dynamic> address) async {
    await _userDoc.set({
      'deliveryAddress': address,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  /// Ensure a profile document exists for a new user.
  Future<void> createUserProfileIfNeeded() async {
    final snap = await _userDoc.get();
    if (!snap.exists) {
      final user = FirebaseAuth.instance.currentUser;
      await _userDoc.set({
        'name': user?.displayName ?? '',
        'email': user?.email ?? '',
        'address': '',
        'isDarkMode': false,
        'currency': 'LKR',
        'language': 'English',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
  }

  // ══════════════════════════════════════════════════════════════
  //  USER SETTINGS  (theme / currency / language)
  // ══════════════════════════════════════════════════════════════

  /// Persist user preferences to Firestore.
  Future<void> updateUserSettings({
    required bool isDarkMode,
    required String currency,
    required String language,
  }) async {
    await _userDoc.set({
      'isDarkMode': isDarkMode,
      'currency': currency,
      'language': language,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  // ══════════════════════════════════════════════════════════════
  //  PROFILE PHOTO  (base64 stored in user doc)
  // ══════════════════════════════════════════════════════════════

  /// Save a base64-encoded profile photo.
  Future<void> updateProfilePhoto(String base64Image) async {
    await _userDoc.set({
      'profilePhoto': base64Image,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  /// Remove the profile photo.
  Future<void> removeProfilePhoto() async {
    await _userDoc.update({
      'profilePhoto': FieldValue.delete(),
    });
  }

  // ══════════════════════════════════════════════════════════════
  //  PASSWORD  (stored in Firestore alongside Auth)
  // ══════════════════════════════════════════════════════════════

  /// Store the updated password in Firestore.
  Future<void> updatePasswordInFirestore(String password) async {
    await _userDoc.set({
      'password': password,
      'passwordUpdatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  // ══════════════════════════════════════════════════════════════
  //  USER CARDS
  // ══════════════════════════════════════════════════════════════

  /// Save cards list to Firestore.
  Future<void> saveCards(List<Map<String, dynamic>> cards) async {
    await _userDoc.set({
      'savedCards': cards,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  /// Stream cards from Firestore.
  Stream<List<Map<String, dynamic>>> streamCards() {
    return _userDoc.snapshots().map((snap) {
      final data = snap.data();
      if (data == null || !data.containsKey('savedCards')) {
        return <Map<String, dynamic>>[];
      }
      final List<dynamic> list = data['savedCards'] ?? [];
      return list.map((item) => Map<String, dynamic>.from(item as Map)).toList();
    });
  }

  /// Delete all user data from Firestore (cart, orders, and user document).
  Future<void> deleteUserData() async {
    // 1. Delete all cart items
    final cartSnap = await _cartRef.get();
    for (final doc in cartSnap.docs) {
      await doc.reference.delete();
    }

    // 2. Delete all orders
    final ordersSnap = await _ordersRef.get();
    for (final doc in ordersSnap.docs) {
      await doc.reference.delete();
    }

    // 3. Delete user document
    await _userDoc.delete();
  }
}
