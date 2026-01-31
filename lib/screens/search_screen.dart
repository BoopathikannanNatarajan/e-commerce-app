import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../widgets/voice_input.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  List<Map<String, dynamic>> results = [];

  Future<void> searchProducts(String query) async {
    if (query.trim().isEmpty) {
      setState(() => results = []);
      return;
    }
    final snap = await FirebaseFirestore.instance
        .collection('products')
        .where('keywords', arrayContains: query.toLowerCase())
        .get();
    setState(() {
      results = snap.docs.map((d) => {'id': d.id, ...d.data() as Map<String, dynamic>}).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Search Products')),
      body: Column(
        children: [
          VoiceInput(
            hintText: 'Tap mic to search',
            onResult: (text) => searchProducts(text), // Call searchProducts
          ),
          // Display the results
          Expanded(
            child: ListView.builder(
              itemCount: results.length,
              itemBuilder: (context, index) {
                final product = results[index];
                return ListTile(
                  title: Text(product['name'] ?? 'Unnamed Product'),
                  subtitle: Text(product['description'] ?? ''),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
