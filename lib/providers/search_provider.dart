import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SearchProvider with ChangeNotifier {
  List<Map<String, dynamic>> results = [];

  Future<void> searchProducts(String query) async {
    if (query.trim().isEmpty) {
      results = [];
      notifyListeners();
      return;
    }
    final snap = await FirebaseFirestore.instance
        .collection('products')
        .where('keywords', arrayContains: query.toLowerCase())
        .get();
    results = snap.docs.map((d) => {'id': d.id, ...d.data() as Map<String, dynamic>}).toList();
    notifyListeners();
  }
}