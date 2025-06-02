import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  String uid;
  String name;
  String email;
  String nic;
  String address;
  String contactNumber;
  String district;
  String province;
  String dob;
  Map<String, double>? pickupLocation;
  String authProvider;
  DateTime createdAt;
  DateTime updatedAt;
  bool isActive;
  String? defaultPickupAddress; // This can be null

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.nic,
    required this.address,
    required this.contactNumber,
    required this.district,
    required this.province,
    required this.dob,
    this.pickupLocation,
    this.authProvider = 'email',
    required this.createdAt,
    required this.updatedAt,
    this.isActive = true,
    this.defaultPickupAddress,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] as String? ?? '', // Explicit cast and null-check
      name: map['name'] as String? ?? '',
      email: map['email'] as String? ?? '',
      nic: map['nic'] as String? ?? '',
      address: map['address'] as String? ?? '',
      contactNumber: map['contact_number'] as String? ?? '',
      district: map['district'] as String? ?? '',
      province: map['province'] as String? ?? '',
      dob: map['dob'] as String? ?? '',
      pickupLocation: (map['pickup_location'] is Map)
          ? {
        'latitude': (map['pickup_location']['latitude'] as num?)?.toDouble() ?? 0.0, // Handle potential null or non-num
        'longitude': (map['pickup_location']['longitude'] as num?)?.toDouble() ?? 0.0, // Handle potential null or non-num
      }
          : null,
      authProvider: map['auth_provider'] as String? ?? 'email',
      createdAt: (map['created_at'] as Timestamp?)?.toDate() ?? DateTime.now(), // Handle potential null Timestamp
      updatedAt: (map['updated_at'] as Timestamp?)?.toDate() ?? DateTime.now(), // Handle potential null Timestamp
      isActive: map['is_active'] as bool? ?? true, // Explicit cast and null-check
      defaultPickupAddress: map['default_pickup_address'] as String?, // This can genuinely be null from Firestore
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'nic': nic,
      'address': address,
      'contact_number': contactNumber,
      'district': district,
      'province': province,
      'dob': dob,
      if (pickupLocation != null) 'pickup_location': pickupLocation,
      'auth_provider': authProvider,
      'created_at': Timestamp.fromDate(createdAt),
      'updated_at': Timestamp.fromDate(updatedAt),
      'is_active': isActive,
      if (defaultPickupAddress != null)
        'default_pickup_address': defaultPickupAddress,
    };
  }
}