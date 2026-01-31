import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';

import '../widgets/custom_app_bar.dart';
import '../providers/cart_provider.dart'; // optional - used if available

class VendorProductsScreen extends StatefulWidget {
  final String vendorId;
  final String vendorName;
  final Map<String, dynamic> vendor;

  const VendorProductsScreen({
    super.key,
    required this.vendorId,
    required this.vendorName,
    required this.vendor,
  });

  @override
  State<VendorProductsScreen> createState() => _VendorProductsScreenState();
}

class _VendorProductsScreenState extends State<VendorProductsScreen> {
  List<Map<String, dynamic>> products = [];
  bool _isLoading = true;

  // local in-page cart fallback (productId -> qty)
  final Map<String, int> _localCartQty = {};
  final Map<String, Map<String, dynamic>> _localCartItems = {};

  @override
  void initState() {
    super.initState();
    _fetchProducts();
  }

  double get _deliveryCharge {
    final dc = widget.vendor['deliveryCharge'];
    if (dc == null) return 0.0;
    if (dc is num) return dc.toDouble();
    if (dc is String) return double.tryParse(dc) ?? 0.0;
    return 0.0;
  }

  Future<void> _fetchProducts() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('products')
          .where('vendorId', isEqualTo: widget.vendorId)
          .get();

      final loadedProducts = snapshot.docs.map((doc) {
        final data = doc.data();
        debugPrint('Product Data: ${doc.data()}');
        
        return {
          'id': doc.id,
          'name': data['name'] ?? 'Unnamed Product',
          'price': (data['price'] ?? 0).toDouble(),
          'images': List<String>.from(data['images'] ?? []),
          'description': data['description'] ?? '',
          'category': data['category'] ?? 'General',
          'inStock': data['inStock'] ?? true,
        };
      }).toList();

      setState(() {
        products = loadedProducts;
        _isLoading = false;
      });

      // Debug print
      if (products.isNotEmpty) {
        debugPrint('First product images: ${products.first['images']}');
      }
    } catch (e) {
      debugPrint('❌ Error fetching products: $e');
      setState(() {
        products = [];
        _isLoading = false;
      });
    }
  }

  int _qtyFor(String productId) => _localCartQty[productId] ?? 0;

  void _changeQty(String productId, int delta) {
    setState(() {
      final current = _localCartQty[productId] ?? 0;
      final next = (current + delta).clamp(0, 99);
      if (next == 0) {
        _localCartQty.remove(productId);
        _localCartItems.remove(productId);
      } else {
        _localCartQty[productId] = next;
      }
    });
  }

  double get _localCartSubtotal {
    double total = 0;
    _localCartQty.forEach((pid, qty) {
      final item = _localCartItems[pid];
      if (item != null) total += (item['price'] ?? 0.0) * qty;
    });
    return total;
  }

  double get _cartTotalWithDelivery => _localCartSubtotal + _deliveryCharge;

  // safe helper to get first image URL
  String _firstImage(Map<String, dynamic> product) {
    final imgs = product['images'];
    if (imgs == null) return '';
    if (imgs is List) {
      if (imgs.isNotEmpty) return imgs.first?.toString() ?? '';
      return '';
    }
    if (imgs is String) return imgs;
    return '';
  }

  Future<void> _addToCart(Map<String, dynamic> product, int qty) async {
    if (qty <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select quantity before adding.')),
      );
      return;
    }

    final imageUrl = _firstImage(product);

    // Use app-level CartProvider if available
    try {
      final cart = Provider.of<CartProvider>(context, listen: false);
      cart.addItem(
        product['id'],
        product['name'],
        product['price'],
        qty, // positional qty per CartProvider signature
        imageUrl: imageUrl.isNotEmpty ? imageUrl : null,
        vendorId: widget.vendorId,
        deliveryCharge: _deliveryCharge,
      );

      // Navigate to cart screen after adding
      Navigator.pushNamed(context, '/cart');
      return;
    } catch (e) {
      debugPrint('CartProvider not available or failed: $e');
      // Fallback to local cart
    }

    // Local fallback: store product + quantity in local maps
    setState(() {
      _localCartQty[product['id']] = (_localCartQty[product['id']] ?? 0) + qty;
      _localCartItems[product['id']] = {
        'id': product['id'],
        'name': product['name'],
        'price': product['price'],
        'image': imageUrl,
        'vendorId': widget.vendorId,
        'deliveryCharge': _deliveryCharge,
      };
    });

    // Navigate to cart screen (cart_screen.dart should read from provider ideally;
    // if you rely on local fallback you may need to update cart_screen to read local maps)
    Navigator.pushNamed(context, '/cart');
  }

  // Replace popup with navigation to cart screen
  void _openCartScreen() {
    Navigator.pushNamed(context, '/cart');
  }

  Widget _buildQtySelector(String productId) {
    final qty = _qtyFor(productId);
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: Colors.grey[100],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.remove, size: 18),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            onPressed: () => _changeQty(productId, -1),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text('$qty', style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
          IconButton(
            icon: const Icon(Icons.add, size: 18),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            onPressed: () => _changeQty(productId, 1),
          ),
        ],
      ),
    );
  }

  Widget _buildProductCard(Map<String, dynamic> product) {
    final pid = product['id'] as String;
    final qty = _qtyFor(pid);
    final productImage = _firstImage(product);
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            // Product Image
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: CachedNetworkImage(
                imageUrl: productImage.isNotEmpty ? productImage : 'https://via.placeholder.com/100',
                width: 90,
                height: 90,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  color: Colors.grey[200],
                  width: 90,
                  height: 90,
                  child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                ),
                errorWidget: (context, url, error) {
                  debugPrint('❌ Image error: $error for URL: $url');
                  return Container(
                    color: Colors.grey[200],
                    width: 90,
                    height: 90,
                    child: const Icon(Icons.image_not_supported),
                  );
                },
              ),
            ),
            const SizedBox(width: 12),
            // Details + actions
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product['name'],
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Text('₹${(product['price'] as double).toStringAsFixed(2)}',
                      style: TextStyle(color: Colors.green[700], fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Text(
                    product['description'] ?? '',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: Colors.grey[600], fontSize: 12),
                  ),
                  const SizedBox(height: 8),
                  // Use Flexible layout to avoid overflow on small screens
                  Row(
                    children: [
                      _buildQtySelector(pid),
                      const SizedBox(width: 12),
                      // Make button flexible so it doesn't overflow
                      Expanded(
                        child: SizedBox(
                          height: 40,
                          child: ElevatedButton(
                            onPressed: product['inStock']
                                ? () async {
                                    final addQty = qty > 0 ? qty : 1;
                                    await _addToCart(product, addQty);
                                    // reset selected qty for product after adding
                                    setState(() {
                                      _localCartQty.remove(pid);
                                    });
                                  }
                                : null,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            child: const FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text('Add to cart'),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vendorImage = widget.vendor['imageUrl'] ?? '';
    final vendorCategory = widget.vendor['category'] ?? '';
    final vendorRating = widget.vendor['rating'] ?? 0.0;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: CustomAppBar(
        title: widget.vendorName,
        subtitle: vendorCategory.isNotEmpty ? '$vendorCategory • ${_deliveryCharge > 0 ? "Delivery ₹${_deliveryCharge.toStringAsFixed(0)}" : "Free Delivery"}' : null,
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.white),
            onPressed: () {
            },
          ),
          IconButton(
            icon: const Icon(Icons.shopping_cart_outlined, color: Colors.white),
            onPressed: _openCartScreen,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Vendor header (different styled UI)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.all(12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.green.shade600.withOpacity(0.12), Colors.white],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey[200]!),
                  ),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: CachedNetworkImage(
                          imageUrl: vendorImage.isNotEmpty ? vendorImage : 'https://via.placeholder.com/120',
                          width: 88,
                          height: 88,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => Container(
                            color: Colors.grey[200],
                            width: 88,
                            height: 88,
                            child: const Center(child: CircularProgressIndicator()),
                          ),
                          errorWidget: (context, url, error) => Container(
                            color: Colors.grey[200],
                            width: 88,
                            height: 88,
                            child: const Icon(Icons.store, size: 36),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(widget.vendorName,
                                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Icon(Icons.star, color: Colors.amber[700], size: 16),
                                const SizedBox(width: 6),
                                Text('$vendorRating', style: const TextStyle(fontWeight: FontWeight.w600)),
                                const SizedBox(width: 12),
                                Flexible(child: Text(vendorCategory, style: TextStyle(color: Colors.grey[700]))),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _deliveryCharge > 0 ? 'Delivery: ₹${_deliveryCharge.toStringAsFixed(2)}' : 'Free delivery',
                              style: TextStyle(color: Colors.grey[700]),
                            ),
                          ],
                        ),
                      ),
                      ElevatedButton(
                        onPressed: _openCartScreen,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: const Text('View Cart'),
                      ),
                    ],
                  ),
                ),

                // Product list
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _fetchProducts,
                    child: products.isEmpty
                        ? ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            children: [
                              const SizedBox(height: 80),
                              Center(
                                child: Column(
                                  children: [
                                    Icon(Icons.storefront_outlined, size: 64, color: Colors.grey[400]),
                                    const SizedBox(height: 12),
                                    const Text('No products available', style: TextStyle(fontSize: 18)),
                                    const SizedBox(height: 6),
                                    Text('This vendor has not added any products yet', style: TextStyle(color: Colors.grey[600])),
                                  ],
                                ),
                              ),
                            ],
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.only(top: 12, bottom: 24),
                            itemCount: products.length,
                            itemBuilder: (context, index) {
                              return _buildProductCard(products[index]);
                            },
                          ),
                  ),
                ),
              ],
            ),
      // removed bottomSheet popup cart; navigation now goes to cart_screen.dart
    );
  }
}
