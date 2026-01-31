import 'package:cloud_firestore/cloud_firestore.dart';

class Product {
  final String id;
  final String name;
  final String description;
  final double price;
  final int stock;
  final String category;
  final String vendorId;
  final String status;
  final List<String> images;
  final Timestamp createdAt;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.stock,
    required this.category,
    required this.vendorId,
    required this.status,
    required this.images,
    required this.createdAt,
  });

  factory Product.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Product(
      id: doc.id,
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      price: (data['price'] as num?)?.toDouble() ?? 0.0,
      stock: data['stock'] ?? 0,
      category: data['category'] ?? '',
      vendorId: data['vendorId'] ?? '',
      status: data['status'] ?? '',
      images: List<String>.from(data['images'] ?? []),
      createdAt: data['createdAt'] ?? Timestamp.now(),
    );
  }
}
