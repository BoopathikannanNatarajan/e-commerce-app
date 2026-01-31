// ...new file...
class Address {
  final String id;
  final String label; // e.g., Home, Work
  final String street;
  final String city;
  final String pincode;
  final double? lat;
  final double? lng;

  Address({
    required this.id,
    required this.label,
    required this.street,
    required this.city,
    required this.pincode,
    this.lat,
    this.lng,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'label': label,
      'street': street,
      'city': city,
      'pincode': pincode,
      'lat': lat,
      'lng': lng,
    };
  }

  factory Address.fromMap(Map<String, dynamic> m) {
    return Address(
      id: m['id']?.toString() ?? DateTime.now().toIso8601String(),
      label: m['label']?.toString() ?? '',
      street: m['street']?.toString() ?? '',
      city: m['city']?.toString() ?? '',
      pincode: m['pincode']?.toString() ?? '',
      lat: m['lat'] is num ? (m['lat'] as num).toDouble() : null,
      lng: m['lng'] is num ? (m['lng'] as num).toDouble() : null,
    );
  }
}