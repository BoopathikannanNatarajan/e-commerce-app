import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product_model.dart';

class ProductStore {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ✅ Fetch all active products
  Stream<List<Product>> getProducts() {
    return _db
        .collection('products')
        .where('status', isEqualTo: 'active') // Only show active products
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Product.fromDoc(doc)).toList());
  }
}
