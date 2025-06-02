import 'package:cloud_firestore/cloud_firestore.dart'; // Import for Timestamp.toDate()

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
  final double price; // Price is a top-level field for the notification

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
        return double.tryParse(value) ?? 0.0; // Default to 0.0 if parsing fails
      }
      return 0.0;
    }

    return HarvestNotificationModel(
      id: documentId,
      pickupLocation: PickupLocation.fromMap(data['pickup_location']),
      products: (data['products'] as List<dynamic>?)
          ?.map((product) => Product.fromMap(product as Map<String, dynamic>))
          .toList() ?? [], // Handle potential null 'products' or empty list
      notes: data['notes'] as String?, // Cast to String?
      farmerId: data['farmer_id'] as String, // Assume farmer_id is always present
      referenceNumber: data['referenceNumber'] as String? ?? '', // Use 'referenceNumber' from data, default to empty string
      createdAt: (data['created_at'] as Timestamp?)?.toDate(), // Safely convert Timestamp to DateTime
      status: data['status'] as String? ?? 'Pending', // Default to 'Pending'
      isComplete: data['isComplete'] as bool? ?? false, // Default to false
      isActive: data['isActive'] as bool? ?? false, // Default to false
      price: _parsePrice(data['price']), // Use the helper function here
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'pickup_location': pickupLocation.toMap(),
      'products': products.map((product) => product.toMap()).toList(),
      'notes': notes,
      'farmer_id': farmerId,
      'created_at': createdAt != null ? Timestamp.fromDate(createdAt!) : null, // Convert DateTime to Timestamp
      'status': status,
      'isComplete': isComplete,
      'isActive': isActive,
      'referenceNumber': referenceNumber, // Ensure this matches the field name in Firestore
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
  final String? address; // This will now hold default_pickup_address or an explicitly named 'address'
  final bool? isDefault;
  final double? price; // Keeping this as it appeared under pickup_location in one image, though less consistent

  PickupLocation({
    this.accuracy,
    this.latitude,
    this.longitude,
    required this.type,
    this.address,
    this.isDefault,
    this.price,
  });

  factory PickupLocation.fromMap(Map<String, dynamic> data) {
    // Helper to safely parse price, handling both num and String within PickupLocation
    double? _parsePrice(dynamic value) {
      if (value is num) {
        return value.toDouble();
      } else if (value is String) {
        return double.tryParse(value) ?? 0.0;
      }
      return null; // Return null if not a valid number or string
    }

    return PickupLocation(
      accuracy: (data['accuracy'] as num?)?.toDouble(),
      latitude: (data['latitude'] as num?)?.toDouble(),
      longitude: (data['longitude'] as num?)?.toDouble(),
      type: data['type'] as String? ?? 'address', // Default to 'address' if type is missing
      // Prioritize 'default_pickup_address', then 'address'
      address: data['default_pickup_address'] as String? ?? data['address'] as String?,
      isDefault: data['isDefault'] as bool? ?? false,
      price: _parsePrice(data['price']), // Parse price within PickupLocation if present
    );
  }

  Map<String, dynamic> toMap() {
    final Map<String, dynamic> data = {'type': type};

    if (accuracy != null) data['accuracy'] = accuracy;
    if (latitude != null) data['latitude'] = latitude;
    if (longitude != null) data['longitude'] = longitude;
    // Use 'default_pickup_address' for address type, or just 'address'
    if (address != null) {
      if (type == 'address' && isDefault == true) {
        data['default_pickup_address'] = address;
      } else {
        data['address'] = address;
      }
    }
    if (isDefault != null) data['isDefault'] = isDefault;
    if (price != null) data['price'] = price;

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
        return double.tryParse(value) ?? 0.0; // Default to 0.0 if parsing fails
      }
      return 0.0;
    }

    return Product(
      amount: _parseAmount(data['amount']),
      productName: data['productName'] as String? ?? '', // Default to empty string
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