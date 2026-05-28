class Product {
  final String id;
  final String name;
  final double price;
  final double rating;
  final String imageAsset; // local asset (high-res upscaled)
  //final String imageNetwork; // high-res network fallback URL
  final String description;
  final List<String> sizes;
  final String category;
  bool isFavorite;

  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.rating,
    required this.imageAsset,
    //required this.imageNetwork,
    required this.description,
    required this.sizes,
    required this.category,
    this.isFavorite = false,
  });

  /// Create a Product from a Firestore document map.
  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'] as String,
      name: map['name'] as String,
      price: (map['price'] as num).toDouble(),
      rating: (map['rating'] as num).toDouble(),
      imageAsset: map['imageAsset'] as String,
      description: map['description'] as String,
      sizes: List<String>.from(map['sizes'] ?? []),
      category: map['category'] as String,
      isFavorite: map['isFavorite'] as bool? ?? false,
    );
  }

  /// Convert a Product to a Firestore-compatible map.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'rating': rating,
      'imageAsset': imageAsset,
      'description': description,
      'sizes': sizes,
      'category': category,
      'isFavorite': isFavorite,
    };
  }
}

class CartItem {
  final Product product;
  String selectedSize;
  int quantity;

  CartItem({
    required this.product,
    required this.selectedSize,
    this.quantity = 1,
  });
}

final List<Product> sampleProducts = [
  Product(
    id: '1',
    name: 'Lustrous Silk Blouse in Champagne',
    price: 8500,
    rating: 4.9,
    imageAsset: 'assets/images/blouse.jpg',
    //imageNetwork: 'https://images.unsplash.com/photo-1551163943-3f6a855d1153?w=800&q=95&fit=crop',
    description: 'A gorgeous champagne silk blouse that radiates elegance. '
        'The soft lustre and relaxed silhouette make it perfect for '
        'both professional settings and evening occasions.',
    sizes: ['S', 'M', 'L', 'XL', '2XL'],
    category: 'Woman',
  ),
  Product(
    id: '2',
    name: 'Sculptural Handbag',
    price: 255000,
    rating: 4.8,
    imageAsset: 'assets/images/handbag.png',
    //imageNetwork: 'https://images.unsplash.com/photo-1548036328-c9fa89d128fa?w=800&q=95&fit=crop',
    description: 'A stunning structured handbag with clean architectural lines '
        'and premium full-grain leather. The deep navy finish with '
        'gold hardware elevates any look effortlessly.',
    sizes: ['One Size'],
    category: 'Woman',
  ),
  Product(
    id: '3',
    name: 'Leather Chelsea Boot',
    price: 126000,
    rating: 4.6,
    imageAsset: 'assets/images/boot.jpg',
    //imageNetwork: 'https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=800&q=95&fit=crop',
    description: 'Premium full-grain leather Chelsea boots with a sleek brogue '
        'detailing. Built to last a lifetime — easy slip-on design '
        'pairs with everything from denim to tailored trousers.',
    sizes: ['40', '41', '42', '43', '44'],
    category: 'Men',
  ),
  Product(
    id: '4',
    name: 'Tiered Floral Silk Gown',
    price: 9999,
    rating: 4.7,
    imageAsset: 'assets/images/floral_gown.jpg',
    //imageNetwork: 'https://images.unsplash.com/photo-1572804013309-59a88b7e92f1?w=800&q=95&fit=crop',
    description: 'A flowing tiered gown in lightweight silk with a vibrant '
        'floral print. The V-neck and flutter sleeves create a '
        'romantic silhouette perfect for summer events.',
    sizes: ['S', 'M', 'L', 'XL', '2XL'],
    category: 'Woman',
  ),
  Product(
    id: '5',
    name: 'Luxury Silk Blazer',
    price: 42000,
    rating: 4.8,
    imageAsset: 'assets/images/blazer.jpg',
    //imageNetwork: 'https://images.unsplash.com/photo-1594938298603-c8148c4b4978?w=800&q=95&fit=crop',
    description: 'A masterfully tailored silk blazer with satin lapels and a '
        'refined dark finish. The structured silhouette commands '
        'attention at formal events and business meetings alike.',
    sizes: ['S', 'M', 'L', 'XL'],
    category: 'Woman',
  ),
  Product(
    id: '6',
    name: 'Calfskin Leather Belt',
    price: 14000,
    rating: 4.5,
    imageAsset: 'assets/images/belt.jpg',
    //imageNetwork: 'https://images.unsplash.com/photo-1624222247344-550fb60583dc?w=800&q=95&fit=crop',
    description: 'Hand-stitched calfskin leather belt with a brushed-silver '
        'single-prong buckle. A wardrobe essential that transitions '
        'seamlessly from casual to formal wear.',
    sizes: ['S', 'M', 'L', 'XL'],
    category: 'Men',
  ),

  // ── Kids ──────────────────────────────────────────────
  Product(
    id: '7',
    name: 'Kids Floral Summer Dress',
    price: 3200,
    rating: 4.8,
    imageAsset: 'assets/images/kids_dress.jpg',
    // imageNetwork: 'https://images.unsplash.com/photo-1518831959646-742c3a14ebf7?w=800&q=95&fit=crop',
    description:
        'A bright and cheerful floral dress crafted from soft breathable '
        'cotton. Perfect for sunny days, birthday parties, and school events. '
        'Easy-care fabric that stays vibrant wash after wash.',
    sizes: ['2Y', '4Y', '6Y', '8Y', '10Y'],
    category: 'Kids',
  ),
  Product(
    id: '8',
    name: 'Kids Classic Leather Sneakers',
    price: 5800,
    rating: 4.6,
    imageAsset: 'assets/images/kids_sneakers.jpg',
    // imageNetwork: 'https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=800&q=95&fit=crop',
    description: 'Durable leather sneakers designed for active kids. '
        'Cushioned insoles provide all-day comfort while the '
        'non-slip rubber outsole keeps little ones steady on any surface.',
    sizes: ['28', '29', '30', '31', '32', '33'],
    category: 'Kids',
  ),
  Product(
    id: '9',
    name: 'Kids Premium Wool Jacket',
    price: 7500,
    rating: 4.7,
    imageAsset: 'assets/images/kids_jacket.jpg',
    // imageNetwork: 'https://images.unsplash.com/photo-1519238263530-99bdd11df2ea?w=800&q=95&fit=crop',
    description: 'A cosy premium wool jacket that keeps kids warm in style. '
        'Features a soft inner lining, secure zip pockets, and a '
        'tailored fit that looks great for both casual outings and special occasions.',
    sizes: ['4Y', '6Y', '8Y', '10Y', '12Y'],
    category: 'Kids',
  ),
  Product(
    id: '10',
    name: 'Kids Mini Backpack',
    price: 2900,
    rating: 4.5,
    imageAsset: 'assets/images/kids_bag.jpg',
    // imageNetwork: 'https://images.unsplash.com/photo-1590874103328-eac38a683ce7?w=800&q=95&fit=crop',
    description:
        'A compact and stylish mini backpack perfectly sized for little ones. '
        'Multiple compartments keep essentials organised, while padded '
        'straps ensure comfortable carrying throughout the day.',
    sizes: ['One Size'],
    category: 'Kids',
  ),
];
