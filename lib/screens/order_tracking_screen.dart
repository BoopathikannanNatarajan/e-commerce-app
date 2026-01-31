import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../data/order_store.dart';

class OrderTrackingScreen extends StatefulWidget {
  const OrderTrackingScreen({super.key});

  @override
  State<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends State<OrderTrackingScreen> {
  late List<Map<String, dynamic>> productDetails;
  late String orderId;
  bool _isLoading = false;

  // For selection mode
  bool _selectionMode = false;
  Set<int> _selectedIndexes = {};

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadOrderData();
  }

  void _loadOrderData() {
    setState(() => _isLoading = true);

    final routeArgs = ModalRoute.of(context)!.settings.arguments;
    Map<String, dynamic> args = {};

    if (routeArgs is Map<String, dynamic>) {
      args = routeArgs;
    } else if (routeArgs is String) {
      args = {'orderId': routeArgs, 'products': <Map<String, dynamic>>[]};
    }

    orderId = args['orderId'] ?? OrderStore.orderId;
    productDetails = (args['products'] != null && (args['products'] as List).isNotEmpty)
        ? List<Map<String, dynamic>>.from(args['products'])
        : List<Map<String, dynamic>>.from(OrderStore.products);

    setState(() => _isLoading = false);
  }

  final steps = [
    {'title': 'Order Placed', 'done': true, 'time': '10:00 AM', 'icon': Icons.shopping_cart},
    {'title': 'Order Confirmed', 'done': true, 'time': '10:05 AM', 'icon': Icons.check_circle},
    {'title': 'Preparing Order', 'done': true, 'time': '10:30 AM', 'icon': Icons.restaurant},
    {'title': 'Out for Delivery', 'done': false, 'time': '--', 'icon': Icons.delivery_dining},
    {'title': 'Delivered', 'done': false, 'time': '--', 'icon': Icons.home},
  ];

  void _showDeleteDialog() {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.delete_outline, size: 48, color: Colors.red[400]),
              const SizedBox(height: 16),
              const Text(
                'Remove Selected Products',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Text(
                _selectedIndexes.isEmpty
                    ? 'Please select at least one product to remove.'
                    : 'Are you sure you want to remove the selected products from your order?',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(color: Colors.grey[300]!),
                        ),
                      ),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _selectedIndexes.isEmpty
                          ? null
                          : () {
                              setState(() {
                                // Remove selected products
                                productDetails = [
                                  for (int i = 0; i < productDetails.length; i++)
                                    if (!_selectedIndexes.contains(i)) productDetails[i]
                                ];
                                OrderStore.products = List<Map<String, dynamic>>.from(productDetails);
                                _selectedIndexes.clear();
                                _selectionMode = false;
                              });
                              Navigator.of(ctx).pop();
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: const Text('Selected products removed from order'),
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  backgroundColor: Colors.green[600],
                                ),
                              );
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red[400],
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Delete',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOrderHeader() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: const EdgeInsets.only(bottom: 16),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.green[700]!,
              Colors.green[500]!,
            ],
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Icon(Icons.receipt_long, color: Colors.white, size: 36),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Order #$orderId',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Your order is being processed',
                    style: TextStyle(
                      fontSize: 15,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderedProducts() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.shopping_bag, color: Colors.green[600], size: 24),
                const SizedBox(width: 8),
                Text(
                  'Ordered Products (${productDetails.length})',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.green[800],
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: Icon(
                    _selectionMode ? Icons.close : Icons.delete_outline,
                    color: Colors.red[400],
                  ),
                  tooltip: _selectionMode ? 'Cancel Selection' : 'Delete Products',
                  onPressed: () {
                    setState(() {
                      if (_selectionMode) {
                        _selectionMode = false;
                        _selectedIndexes.clear();
                      } else {
                        _selectionMode = true;
                      }
                    });
                  },
                ),
                if (_selectionMode)
                  IconButton(
                    icon: const Icon(Icons.check, color: Colors.green),
                    tooltip: 'Delete Selected',
                    onPressed: () {
                      _showDeleteDialog();
                    },
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (productDetails.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Center(
                  child: Column(
                    children: [
                      Icon(Icons.remove_shopping_cart,
                          size: 48,
                          color: Colors.grey[400]),
                      const SizedBox(height: 8),
                      const Text(
                        'No products in this order',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.4,
                ),
                child: ListView.separated(
                  shrinkWrap: true,
                  physics: const ClampingScrollPhysics(),
                  itemCount: productDetails.length,
                  separatorBuilder: (ctx, index) => const Divider(height: 1),
                  itemBuilder: (ctx, index) {
                    final p = productDetails[index];
                    final selected = _selectedIndexes.contains(index);
                    return GestureDetector(
                      onTap: _selectionMode
                          ? () {
                              setState(() {
                                if (selected) {
                                  _selectedIndexes.remove(index);
                                } else {
                                  _selectedIndexes.add(index);
                                }
                              });
                            }
                          : null,
                      child: Container(
                        color: _selectionMode && selected
                            ? Colors.red[50]
                            : Colors.transparent,
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 0),
                          leading: Stack(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.network(
                                  p['imageUrl'] as String? ?? '',
                                  width: 60,
                                  height: 60,
                                  fit: BoxFit.cover,
                                  errorBuilder: (ctx, error, stack) => Container(
                                    width: 60,
                                    height: 60,
                                    color: Colors.grey[200],
                                    child: const Icon(Icons.image_not_supported),
                                  ),
                                ),
                              ),
                              if (_selectionMode)
                                Positioned(
                                  top: 0,
                                  left: 0,
                                  child: Checkbox(
                                    value: selected,
                                    onChanged: (val) {
                                      setState(() {
                                        if (val == true) {
                                          _selectedIndexes.add(index);
                                        } else {
                                          _selectedIndexes.remove(index);
                                        }
                                      });
                                    },
                                    activeColor: Colors.red[400],
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          title: Text(
                            p['name'].toString(),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 2,
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Qty: ${p['qty']}',
                                style: const TextStyle(fontSize: 13),
                              ),
                              if (p['type'] != null && p['type'].toString().isNotEmpty)
                                Text(
                                  'Type: ${p['type']}',
                                  style: const TextStyle(fontSize: 13),
                                ),
                            ],
                          ),
                          trailing: SizedBox(
                            width: 80,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '₹${p['price']}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green[700],
                                    fontSize: 15,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          minVerticalPadding: 0,
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderTimeline() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.timeline, color: Colors.green[600], size: 24),
                const SizedBox(width: 8),
                const Text(
                  'Order Status',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...steps.map((step) {
              final isDone = step['done'] == true;
              final isLast = steps.indexOf(step) == steps.length - 1;

              return Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Column(
                        children: [
                          Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              color: isDone ? Colors.green : Colors.grey[300],
                              shape: BoxShape.circle,
                            ),
                            child: isDone
                                ? const Icon(Icons.check,
                                    size: 16,
                                    color: Colors.white)
                                : null,
                          ),
                          if (!isLast)
                            Container(
                              width: 2,
                              height: 40,
                              color: isDone ? Colors.green : Colors.grey[300],
                            ),
                        ],
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              step['title'].toString(),
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: isDone ? Colors.green[800] : Colors.black87,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              step['time'].toString(),
                              style: TextStyle(
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (!isLast) const SizedBox(height: 8),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        children: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.home, size: 24),
              label: const Text('Back to Home'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green[600],
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () => Navigator.of(context).pushReplacementNamed('/home'),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.support_agent, size: 24),
              label: const Text('Support'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange[600],
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (ctx) => Dialog(
                    backgroundColor: Colors.transparent,
                    child: SingleChildScrollView(
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.headset_mic,
                                size: 48,
                                color: Colors.green[600]),
                            const SizedBox(height: 16),
                            const Text(
                              'Need Help?',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'Our support team is available 24/7 to assist you with your order.',
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Email: support@grocerlink.com\nPhone: 1800-123-456',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 24),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: () => Navigator.of(ctx).pop(),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green[600],
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: const Text('Got It'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
                child: Column(
                  children: [
                    _buildOrderHeader().animate().fadeIn(delay: 100.ms),
                    _buildOrderedProducts().animate().fadeIn(delay: 200.ms),
                    const SizedBox(height: 16),
                    _buildOrderTimeline().animate().fadeIn(delay: 300.ms),
                    _buildActionButtons().animate().fadeIn(delay: 400.ms),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Text(
                        'Thank you for shopping with us!',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.green[800],
                        ),
                      ).animate().fadeIn(delay: 500.ms),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}