class CartItem {
  final String productId;
  final String name;
  int qty;
  final double price;
  final String? imageUrl;
  final String? quantityType;
  final String? vendorId;
  final double deliveryCharge;

  CartItem({
    required this.productId,
    required this.name,
    required this.qty,
    required this.price,
    this.imageUrl,
    this.quantityType,
    this.vendorId,
    this.deliveryCharge = 0.0,
  });

  // Add a method to convert CartItem to Map (for order tracking, etc.)
  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'name': name,
      'qty': qty,
      'price': price,
      'imageUrl': imageUrl,
      'type': quantityType,
    };
  }
}