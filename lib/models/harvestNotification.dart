class HarvestNotify {
  final PickupLocation pickupLocation;
  final List<Product> products;
  final String? notes;

  HarvestNotify({
    required this.pickupLocation,
    required this.products,
    this.notes,
  });

  factory HarvestNotify.fromJson(Map<String, dynamic> json) {
    return HarvestNotify(
      pickupLocation: PickupLocation.fromJson(json['pickup_location']),
      products: (json['products'] as List)
          .map((product) => Product.fromJson(product))
          .toList(),
      notes: json['notes'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'pickup_location': pickupLocation.toJson(),
      'products': products.map((product) => product.toJson()).toList(),
      'notes': notes,
    };
  }
}

class PickupLocation {
  final double accuracy;
  final double latitude;
  final double longitude;
  final String type;

  PickupLocation({
    required this.accuracy,
    required this.latitude,
    required this.longitude,
    required this.type,
  });

  factory PickupLocation.fromJson(Map<String, dynamic> json) {
    return PickupLocation(
      accuracy: json['accuracy'],
      latitude: json['latitude'],
      longitude: json['longitude'],
      type: json['type'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'accuracy': accuracy,
      'latitude': latitude,
      'longitude': longitude,
      'type': type,
    };
  }
}

class Product {
  final String amount;
  final String productName;

  Product({
    required this.amount,
    required this.productName,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      amount: json['amount'],
      productName: json['productName'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'amount': amount,
      'productName': productName,
    };
  }
}