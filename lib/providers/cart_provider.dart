import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/cart_item.dart';

class CartProvider with ChangeNotifier {
  final Map<String, CartItem> _items = {};

  Map<String, CartItem> get items => {..._items};
  int get itemCount => _items.values.fold(0, (s, e) => s + e.qty);

  double get itemsTotal => _items.values.fold(0.0, (s, e) => s + e.price * e.qty);

  double get deliveryTotal {
    final Map<String, double> vendorCharges = {};
    for (final item in _items.values) {
      final vid = item.vendorId ?? '';
      if (vid.isNotEmpty) {
        vendorCharges[vid] = vendorCharges[vid] == null || vendorCharges[vid]! < item.deliveryCharge
            ? item.deliveryCharge
            : vendorCharges[vid]!;
      }
    }
    return vendorCharges.values.fold(0.0, (s, e) => s + e);
  }

  double get total => itemsTotal + deliveryTotal;

  void addItem(
    String id,
    String name,
    double price,
    int qty, {
    String? imageUrl,
    String? quantityType,
    String? vendorId,
    double deliveryCharge = 0.0,
  }) {
    final key = '$id-${quantityType ?? ''}-${vendorId ?? ''}';
    if (_items.containsKey(key)) {
      _items[key]!.qty += qty;
    } else {
      _items[key] = CartItem(
        productId: id,
        name: name,
        qty: qty,
        price: price,
        imageUrl: imageUrl,
        quantityType: quantityType,
        vendorId: vendorId,
        deliveryCharge: deliveryCharge,
      );
    }
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }

  List<Map<String, dynamic>> get orderedProductsList {
    return _items.values.map((item) => {
          'productId': item.productId,
          'name': item.name,
          'imageUrl': item.imageUrl,
          'qty': item.qty,
          'type': item.quantityType,
          'price': item.price,
          'vendorId': item.vendorId,
          'deliveryCharge': item.deliveryCharge,
        }).toList();
  }

  /// Places an order document in Firestore and clears the cart.
  Future<String> placeOrder({
    required String userId,
    required String recipientName,
    required Map<String, dynamic> deliveryAddress,
  }) async {
    if (_items.isEmpty) throw Exception('Cart empty');
    final order = {
      'userId': userId,
      'recipientName': recipientName,
      'deliveryAddress': deliveryAddress,
      'items': orderedProductsList,
      'subtotal': itemsTotal,
      'deliveryCharge': deliveryTotal,
      'total': total,
      'status': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
    };
    final ref = await FirebaseFirestore.instance.collection('orders').add(order);
    clear();
    return ref.id;
  }
}

