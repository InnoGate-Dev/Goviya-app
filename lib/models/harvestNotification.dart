class HarvestNotificationModel {
  final String id;
  final PickupLocation pickupLocation;
  final String referenceNumber;
  final List<Product> products;
  final String? notes;
  final String farmerId;
  final DateTime? createdAt;
  final String status;
  final bool isComplete;
  final bool isActive;
  final double price;

  HarvestNotificationModel({
    required this.id,
    required this.pickupLocation,
    required this.products,
    required this.referenceNumber,
    required this.price,
    this.notes,
    required this.farmerId,
    this.createdAt,
    required this.status,
    required this.isComplete,
    required this.isActive,
  });

  factory HarvestNotificationModel.fromMap(
      Map<String, dynamic> data,
      String documentId,
      ) {
    // Helper to safely parse price, handling both num and String
    double _parsePrice(dynamic value) {
      if (value is num) {
        return value.toDouble();
      } else if (value is String) {
        return double.tryParse(value) ?? 0.00;
      }
      return 0.00;
    }

    return HarvestNotificationModel(
      id: documentId,
      pickupLocation: PickupLocation.fromMap(data['pickup_location']),
      products: (data['products'] as List)
          .map((product) => Product.fromMap(product))
          .toList(),
      notes: data['notes'],
      farmerId: data['farmer_id'],
      referenceNumber: data['reference_number'] ?? '',
      createdAt: data['created_at']?.toDate(),
      status: data['status'] ?? 'Pending',
      isComplete: data['isComplete'] ?? false,
      isActive: data['isActive'] ?? false,
      price: _parsePrice(data['price']), // Use the helper function here
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'pickup_location': pickupLocation.toMap(),
      'products': products.map((product) => product.toMap()).toList(),
      'notes': notes,
      'farmer_id': farmerId,
      'created_at': createdAt,
      'status': status,
      'isComplete': isComplete,
      'isActive': isActive,
      'reference_number': referenceNumber,
      'price': price,
    };
  }

  // Helper method to convert to Firestore format (excluding id since it's the document ID)
  Map<String, dynamic> toFirestore() {
    final data = toMap();
    data.remove('id'); // Remove id as it's handled by Firestore document ID
    return data;
  }

  // Copy with method for easy updates
  HarvestNotificationModel copyWith({
    String? id,
    PickupLocation? pickupLocation,
    List<Product>? products,
    String? notes,
    String? farmerId,
    DateTime? createdAt,
    String? status,
    bool? isComplete,
    bool? isActive,
    String? referenceNumber,
    double? price,
  }) {
    return HarvestNotificationModel(
      id: id ?? this.id,
      pickupLocation: pickupLocation ?? this.pickupLocation,
      products: products ?? this.products,
      price: price ?? this.price,
      notes: notes ?? this.notes,
      farmerId: farmerId ?? this.farmerId,
      createdAt: createdAt ?? this.createdAt,
      status: status ?? this.status,
      isComplete: isComplete ?? this.isComplete,
      isActive: isActive ?? this.isActive,
      referenceNumber: referenceNumber ?? this.referenceNumber,
    );
  }
}

class PickupLocation {
  final double? accuracy;
  final double? latitude;
  final double? longitude;
  final String type; // 'address', 'coordinates', or 'both'
  final String? address;
  final bool? isDefault;

  PickupLocation({
    this.accuracy,
    this.latitude,
    this.longitude,
    required this.type,
    this.address,
    this.isDefault,
  });

  factory PickupLocation.fromMap(Map<String, dynamic> data) {
    return PickupLocation(
      accuracy: data['accuracy']?.toDouble(),
      latitude: data['latitude']?.toDouble(),
      longitude: data['longitude']?.toDouble(),
      type: data['type'] ?? 'address',
      address: data['address'],
      isDefault: data['isDefault'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    final Map<String, dynamic> data = {'type': type};

    if (accuracy != null) data['accuracy'] = accuracy;
    if (latitude != null) data['latitude'] = latitude;
    if (longitude != null) data['longitude'] = longitude;
    if (address != null) data['address'] = address;
    if (isDefault != null) data['isDefault'] = isDefault;

    return data;
  }

  bool get hasCoordinates => latitude != null && longitude != null;
  bool get hasAddress => address != null && address!.isNotEmpty;

  String get displayLocation {
    if (hasAddress && hasCoordinates) {
      return '$address (${latitude!.toStringAsFixed(6)}, ${longitude!.toStringAsFixed(6)})';
    } else if (hasAddress) {
      return address!;
    } else if (hasCoordinates) {
      return '${latitude!.toStringAsFixed(6)}, ${longitude!.toStringAsFixed(6)}';
    }
    return 'No location specified';
  }
}

class Product {
  final double amount;
  final String productName;

  Product({required this.amount, required this.productName});

  factory Product.fromMap(Map<String, dynamic> data) {
    // Safely parse amount, handling both num and String
    double _parseAmount(dynamic value) {
      if (value is num) {
        return value.toDouble();
      } else if (value is String) {
        return double.tryParse(value) ?? 0.0;
      }
      return 0.0;
    }

    return Product(
      amount: _parseAmount(data['amount']),
      productName: data['productName'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {'amount': amount, 'productName': productName};
  }

  double get numericAmount {
    return amount;
  }

  bool get isValid {
    return productName.isNotEmpty &&
        amount > 0;
  }

  @override
  String toString() {
    return '$productName: ${amount}kg';
  }
}

// Enum for harvest notification status
enum HarvestStatus {
  pending('Pending'),
  accepted('Accepted'),
  inProgress('In Progress'),
  completed('Completed'),
  cancelled('Cancelled');

  const HarvestStatus(this.value);
  final String value;

  static HarvestStatus fromString(String status) {
    return HarvestStatus.values.firstWhere(
          (e) => e.value == status,
      orElse: () => HarvestStatus.pending,
    );
  }
}

// Extension to add convenience methods to HarvestNotificationModel
extension HarvestNotificationModelExtension on HarvestNotificationModel {
  HarvestStatus get harvestStatus => HarvestStatus.fromString(status);

  bool get isPending => status == 'Pending';
  bool get isCompleted => isComplete;
  bool get isCancelled => status == 'Cancelled';

  String get formattedCreatedAt {
    if (createdAt == null) return 'Unknown';
    return '${createdAt!.day}/${createdAt!.month}/${createdAt!.year}';
  }

  double get totalAmount {
    return products.fold(0.0, (sum, product) {
      return sum + product.numericAmount;
    });
  }

  String get productSummary {
    if (products.isEmpty) return 'No products';
    if (products.length == 1) return products.first.toString();
    return '${products.length} products (${totalAmount.toStringAsFixed(1)}kg total)';
  }
}