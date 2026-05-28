import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product.dart';

/// One-time migration function to upload all products from
/// sampleProducts list to the Firestore 'products' collection.
/// Uses the product id as the Firestore document id.
Future<void> uploadProductsToFirestore() async {
  final firestore = FirebaseFirestore.instance;
  final collection = firestore.collection('products');

  for (final product in sampleProducts) {
    await collection.doc(product.id).set({
      'id': product.id,
      'name': product.name,
      'price': product.price,
      'rating': product.rating,
      'imageAsset': product.imageAsset,
      'description': product.description,
      'sizes': product.sizes,
      'category': product.category,
      'isFavorite': product.isFavorite,
    });
  }

  print('Upload complete');
}
