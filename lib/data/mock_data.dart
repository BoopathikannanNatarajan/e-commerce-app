final vendors = [
  {
    'id': 'v1',
    'name': 'Green Fresh Grocery',
    'distanceKm': 0.5,
    'rating': 4.5,
    'description': 'Local vegetables & fruits',
    'imageUrl': 'https://images.unsplash.com/photo-1504674900247-0877df9cc836?auto=format&fit=crop&w=56&q=80'
  },
  {
    'id': 'v2',
    'name': 'Daily Staples',
    'distanceKm': 1.2,
    'rating': 4.2,
    'description': 'Kirana & daily needs',
    'imageUrl': 'https://images.unsplash.com/photo-1504674900247-0877df9cc836?auto=format&fit=crop&w=56&q=80'
  },
  {
    'id': 'v3',
    'name': 'Fruit Plaza',
    'distanceKm': 2.0,
    'rating': 4.7,
    'description': 'Fresh fruits & juices',
    'imageUrl': 'https://images.unsplash.com/photo-1504674900247-0877df9cc836?auto=format&fit=crop&w=56&q=80'
  },
  {
    'id': 'v4',
    'name': 'Organic Basket',
    'distanceKm': 2.8,
    'rating': 4.8,
    'description': 'Organic groceries & snacks',
    'imageUrl': 'https://images.unsplash.com/photo-1502741338009-cac2772e18bc?auto=format&fit=crop&w=56&q=80'
  },
  {
    'id': 'v5',
    'name': 'SuperMart',
    'distanceKm': 3.5,
    'rating': 4.3,
    'description': 'Supermarket essentials',
    'imageUrl': 'https://images.unsplash.com/photo-1519125323398-675f0ddb6308?auto=format&fit=crop&w=56&q=80'
  },
  // New Vendor 1
  {
    'id': 'v6',
    'name': 'Healthy Harvest',
    'distanceKm': 4.1,
    'rating': 4.6,
    'description': 'Health foods & grains',
    'imageUrl': 'https://images.unsplash.com/photo-1465101046530-73398c7f28ca?auto=format&fit=crop&w=56&q=80'
  },
  // New Vendor 2
  {
    'id': 'v7',
    'name': 'Fresh Dairy',
    'distanceKm': 5.0,
    'rating': 4.4,
    'description': 'Milk, cheese & dairy',
    'imageUrl': 'https://images.unsplash.com/photo-1519125323398-675f0ddb6308?auto=format&fit=crop&w=56&q=80'
  },
];

final products = [
  {
    'id': 'p1',
    'vendorId': 'v1',
    'name': 'Tomato (1kg)',
    'price': 50.0,
    'stock': 20,
    'category': 'Vegetables',
    'rating': 4.3,
    'imageUrl': 'https://images.unsplash.com/photo-1502741338009-cac2772e18bc?auto=format&fit=crop&w=80&q=80'
  },
  {
    'id': 'p2',
    'vendorId': 'v1',
    'name': 'Potato (1kg)',
    'price': 30.0,
    'stock': 15,
    'category': 'Vegetables',
    'rating': 4.1,
    'imageUrl': 'https://images.unsplash.com/photo-1465101046530-73398c7f28ca?auto=format&fit=crop&w=80&q=80'
  },
  {
    'id': 'p3',
    'vendorId': 'v2',
    'name': 'Rice (5kg)',
    'price': 450.0,
    'stock': 10,
    'category': 'Staples',
    'rating': 4.4,
    'imageUrl': 'https://images.unsplash.com/photo-1504674900247-0877df9cc836?auto=format&fit=crop&w=80&q=80'
  },
  {
    'id': 'p4',
    'vendorId': 'v2',
    'name': 'Sunflower Oil (1L)',
    'price': 180.0,
    'stock': 8,
    'category': 'Staples',
    'rating': 4.0,
    'imageUrl': 'https://images.unsplash.com/photo-1519864600265-abb23847ef2c?auto=format&fit=crop&w=80&q=80'
  },
  {
    'id': 'p5',
    'vendorId': 'v3',
    'name': 'Banana (1 dozen)',
    'price': 60.0,
    'stock': 25,
    'category': 'Fruits',
    'rating': 4.6,
    'imageUrl': 'https://images.unsplash.com/photo-1574226516831-e1dff420e8f8?auto=format&fit=crop&w=80&q=80'
  },
  {
    'id': 'p6',
    'vendorId': 'v3',
    'name': 'Apple (1kg)',
    'price': 220.0,
    'stock': 12,
    'category': 'Fruits',
    'rating': 4.5,
    'imageUrl': 'https://images.unsplash.com/photo-1567306226416-28f0efdc88ce?auto=format&fit=crop&w=80&q=80'
  },
  {
    'id': 'p7',
    'vendorId': 'v4',
    'name': 'Organic Almonds (250g)',
    'price': 320.0,
    'stock': 10,
    'category': 'Snacks',
    'rating': 4.8,
    'imageUrl': 'https://images.unsplash.com/photo-1504674900247-0877df9cc836?auto=format&fit=crop&w=80&q=80'
  },
  {
    'id': 'p8',
    'vendorId': 'v5',
    'name': 'Milk (1L)',
    'price': 60.0,
    'stock': 20,
    'category': 'Dairy',
    'rating': 4.2,
    'imageUrl': 'https://images.unsplash.com/photo-1519125323398-675f0ddb6308?auto=format&fit=crop&w=80&q=80'
  },
  // Example products for new vendors
  {
    'id': 'p9',
    'vendorId': 'v6',
    'name': 'Quinoa (500g)',
    'price': 180.0,
    'stock': 15,
    'category': 'Grains',
    'rating': 4.7,
    'imageUrl': 'https://images.unsplash.com/photo-1504674900247-0877df9cc836?auto=format&fit=crop&w=80&q=80'
  },
  {
    'id': 'p10',
    'vendorId': 'v7',
    'name': 'Cheddar Cheese (200g)',
    'price': 150.0,
    'stock': 10,
    'category': 'Dairy',
    'rating': 4.5,
    'imageUrl': 'https://images.unsplash.com/photo-1519125323398-675f0ddb6308?auto=format&fit=crop&w=80&q=80'
  },
];