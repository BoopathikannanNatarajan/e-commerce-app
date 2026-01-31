import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../screens/vendor_products_screen.dart';
import '../widgets/custom_app_bar.dart'; // Import CustomAppBar
import '../widgets/voice_input.dart'; // Import VoiceInput

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Map<String, dynamic>> allVendors = [];
  List<Map<String, dynamic>> filteredVendors = [];

  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;
  String _selectedCategory = 'All';

  // NEW: loading state to show spinner only while fetching
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _isSearching = _searchController.text.isNotEmpty;
      });
      _searchVendor(_searchController.text);
    });

    // Start loading and fetch vendors
    _isLoading = true;
    _fetchVendorsFromFirestore();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ✅ Fetch vendors from Firestore
  Future<void> _fetchVendorsFromFirestore() async {
    try {
      final snapshot = await FirebaseFirestore.instance.collection('vendors').get();

      final vendorsData = snapshot.docs.map((doc) {
        final data = doc.data();
        return {
          'id': doc.id,
          'name': data['shopName'] ?? 'Unnamed Vendor', // Changed from 'name' to 'shopName'
          'imageUrl': data['imageUrl'] ?? '', // Matches your Firestore field
          'rating': (data['rating'] ?? 0).toDouble(),
          'distanceKm': data['distanceKm'] ?? 0.0,
          'closingTime': data['closingTime'] ?? '9 PM',
          'tags': List<String>.from(data['tags'] ?? []),
          'category': data['category'] ?? 'General',
        };
      }).toList();

      setState(() {
        allVendors = vendorsData;
        filteredVendors = List.from(allVendors);
        _isLoading = false;
      });
      
      // Debug print to verify data
      debugPrint('Loaded ${vendorsData.length} vendors');
      debugPrint('First vendor name: ${vendorsData.first['name']}');
      
    } catch (e) {
      debugPrint('❌ Firestore fetch error: $e');
      setState(() {
        allVendors = [];
        filteredVendors = [];
        _isLoading = false;
      });
    }
  }

  // ✅ Refresh
  Future<void> _refreshVendors() async {
    setState(() {
      _isLoading = true;
    });
    await _fetchVendorsFromFirestore();
    setState(() {
      _selectedCategory = 'All';
      _searchController.clear();
    });
  }

  // ✅ Search vendor
  void _searchVendor(String query) {
    final q = query.toLowerCase();
    setState(() {
      filteredVendors = allVendors
          .where((v) => v['name'].toString().toLowerCase().contains(q))
          .where((v) => _selectedCategory == 'All' || v['category'] == _selectedCategory)
          .toList();
    });
  }

  void _clearSearch() {
    _searchController.clear();
    _searchVendor('');
  }

  // ✅ Filter category
  void _filterByCategory(String category) {
    setState(() {
      _selectedCategory = category;
      final q = _searchController.text.toLowerCase();
      filteredVendors = allVendors
          .where((v) => category == 'All' || v['category'] == category)
          .where((v) => v['name'].toString().toLowerCase().contains(q))
          .toList();
    });
  }

  // ⭐ Rating Stars
  Widget _buildRatingStars(double rating) {
    int fullStars = rating.floor();
    bool halfStar = (rating - fullStars) >= 0.5;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (int i = 0; i < fullStars; i++)
          const Icon(Icons.star_rounded, color: Colors.amber, size: 16),
        if (halfStar)
          const Icon(Icons.star_half_rounded, color: Colors.amber, size: 16),
        for (int i = 0; i < 5 - fullStars - (halfStar ? 1 : 0); i++)
          const Icon(Icons.star_outline_rounded, color: Colors.amber, size: 16),
        const SizedBox(width: 4),
        Text(
          rating.toStringAsFixed(1),
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  // 🏷️ Category Chip
  Widget _buildCategoryChip(String label, IconData icon, bool isActive) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        avatar: Icon(icon, size: 16),
        selected: isActive,
        onSelected: (bool selected) {
          _filterByCategory(selected ? label : 'All');
        },
        backgroundColor: Colors.grey[100],
        selectedColor: Colors.green[400],
        labelStyle: TextStyle(
          color: isActive ? Colors.white : Colors.grey[800],
          fontSize: 12,
        ),
        shape: StadiumBorder(
          side: BorderSide(
            color: isActive ? Colors.green[600]! : Colors.grey[300]!,
          ),
        ),
      ),
    );
  }

  // 🛍️ Vendor Card
  Widget _buildVendorCard(Map<String, dynamic> vendor) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => VendorProductsScreen(
                vendorId: vendor['id'],
                vendorName: vendor['name'],
                vendor: vendor, // Pass entire vendor map for additional details
              ),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: CachedNetworkImage(
                  imageUrl: vendor['imageUrl'].isNotEmpty
                      ? vendor['imageUrl']
                      : 'https://via.placeholder.com/80',
                  width: 80,
                  height: 80,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => const Center(
                      child: CircularProgressIndicator(strokeWidth: 1.5)),
                  errorWidget: (context, url, error) =>
                      const Icon(Icons.error_outline, color: Colors.red),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      vendor['name'],
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    const SizedBox(height: 4),
                    _buildRatingStars(vendor['rating']),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.access_time, size: 14, color: Colors.grey),
                        const SizedBox(width: 4),
                        Text(
                          'Open until ${vendor['closingTime']}',
                          style: const TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 4,
                      children: [
                        for (var tag in (vendor['tags'] ?? []).take(2))
                          Chip(
                            label: Text(tag),
                            backgroundColor: Colors.grey[100],
                            labelStyle: const TextStyle(fontSize: 10),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 🌍 Explore Bottom Sheet
  void _showExplorePopup(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          height: 250,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Explore Options',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              ListTile(
                leading: const Icon(Icons.location_on, color: Colors.green),
                title: const Text('Nearby Locations'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.of(context).pushNamed('/explore-locations');
                },
              ),
              ListTile(
                leading: const Icon(Icons.local_offer, color: Colors.green),
                title: const Text('Special Offers'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.of(context).pushNamed('/special-offers');
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // ❤️ Favorites Popup
  void _showFavoritesPopup(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Your Favorites'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('View and manage your favorite vendors and items'),
              const SizedBox(height: 20),
              Image.asset('assets/favorites_empty.png', height: 100),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.of(context).pushNamed('/favorites');
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text('View Favorites'),
              ),
            ],
          ),
        );
      },
    );
  }

  // ⚙️ More Options
  void _showMoreOptionsPopup(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      isScrollControlled: true,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 60,
              height: 5,
              decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(5)),
            ),
            const SizedBox(height: 20),
            const Text('More Options',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            GridView.count(
              shrinkWrap: true,
              crossAxisCount: 3,
              childAspectRatio: 0.9,
              children: [
                _buildMenuOption(Icons.history, 'History', () {
                  Navigator.pop(context);
                  Navigator.of(context).pushNamed('/history');
                }),
                _buildMenuOption(Icons.settings, 'Settings', () {
                  Navigator.pop(context);
                  Navigator.of(context).pushNamed('/settings');
                }),
                _buildMenuOption(Icons.help_outline, 'Help', () {
                  Navigator.pop(context);
                  Navigator.of(context).pushNamed('/help');
                }),
                _buildMenuOption(Icons.info_outline, 'About', () {
                  Navigator.pop(context);
                  Navigator.of(context).pushNamed('/about');
                }),
                _buildMenuOption(Icons.contact_support, 'Contact', () {
                  Navigator.pop(context);
                  Navigator.of(context).pushNamed('/contact');
                }),
                _buildMenuOption(Icons.exit_to_app, 'Logout', () {
                  Navigator.pop(context);
                }),
              ],
            ),
          ]),
        );
      },
    );
  }

  // 🔘 Menu Option Tile
  Widget _buildMenuOption(IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: Colors.green[50],
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(icon, color: Colors.green),
          ),
          const SizedBox(height: 8),
          Text(label,
              style: const TextStyle(fontSize: 12),
              textAlign: TextAlign.center),
        ],
      ),
    );
  }

  // 🧭 Build UI
  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: CustomAppBar(
        title: 'Namma Mart',
        subtitle: 'Fresh groceries at your doorstep',
        showBackButton: false,
        onLogoTap: () {
          // Refresh or go to home
          _refreshVendors();
        },
      ),
      body: RefreshIndicator(
        onRefresh: _refreshVendors,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Hello, Good Morning!',
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey[800])),
                      const SizedBox(height: 4),
                      Text('Find fresh groceries near you',
                          style: TextStyle(fontSize: 14, color: Colors.grey[600])),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                            hintText: 'Search vendors, products...',
                            prefixIcon:
                                const Icon(Icons.search, color: Colors.grey),
                            suffixIcon: _isSearching
                                ? IconButton(
                                    icon: const Icon(Icons.close,
                                        color: Colors.grey),
                                    onPressed: _clearSearch)
                                : null,
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide.none)),
                        onChanged: _searchVendor,
                      ),
                      const SizedBox(height: 16),
                      // Add VoiceInput widget here
                      VoiceInput(
                        hintText: 'Tap mic to search',
                        onResult: (text) {
                          _searchController.text = text; // Set the recognized text
                          _searchVendor(text); // Trigger search
                        },
                      ),
                      const SizedBox(height: 16),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(children: [
                          _buildCategoryChip(
                              'All', Icons.store, _selectedCategory == 'All'),
                          _buildCategoryChip('Vegetables', Icons.eco,
                              _selectedCategory == 'Vegetables'),
                          _buildCategoryChip('Fruits', Icons.apple,
                              _selectedCategory == 'Fruits'),
                          _buildCategoryChip('Meat', Icons.set_meal,
                              _selectedCategory == 'Meat'),
                          _buildCategoryChip('Dairy', Icons.local_drink,
                              _selectedCategory == 'Dairy'),
                          _buildCategoryChip('Bakery', Icons.bakery_dining,
                              _selectedCategory == 'Bakery'),
                        ]),
                      )
                    ]),
              ),
            ),
            if (_isLoading)
              SliverFillRemaining(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      CircularProgressIndicator(),
                      SizedBox(height: 12),
                      Text('Loading vendors...'),
                    ],
                  ),
                ),
              )
            else if (filteredVendors.isEmpty)
              SliverFillRemaining(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.search_off,
                        size: 60,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No vendors found',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Try a different search term or category',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[500],
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _refreshVendors,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              )
            else
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) => _buildVendorCard(filteredVendors[index]),
                  childCount: filteredVendors.length,
                ),
              ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
          backgroundColor: Colors.green,
          onPressed: () => Navigator.of(context).pushNamed('/tracking'),
          icon: const Icon(Icons.local_shipping),
          label: const Text('Track Order')),
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                    icon: const Icon(Icons.home_filled, color: Colors.green),
                    onPressed: () {}),
                IconButton(
                    icon: const Icon(Icons.explore_outlined),
                    onPressed: () => _showExplorePopup(context)),
                IconButton(
                    icon: const Icon(Icons.favorite_outline),
                    onPressed: () => _showFavoritesPopup(context)),
                IconButton(
                    icon: const Icon(Icons.more_horiz),
                    onPressed: () => _showMoreOptionsPopup(context)),
              ]),
        ),
      ),
    );
  }
}
