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
  String? defaultPickupAddress;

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
      uid: map['uid'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      nic: map['nic'] ?? '',
      address: map['address'] ?? '',
      contactNumber: map['contact_number'] ?? '',
      district: map['district'] ?? '',
      province: map['province'] ?? '',
      dob: map['dob'] ?? '',
      pickupLocation: map['pickup_location'] != null
          ? {
        'latitude': (map['pickup_location']['latitude'] as num).toDouble(),
        'longitude': (map['pickup_location']['longitude'] as num).toDouble(),
      }
          : null,
      authProvider: map['auth_provider'] ?? 'email',
      createdAt: (map['created_at'] as Timestamp).toDate(),
      updatedAt: (map['updated_at'] as Timestamp).toDate(),
      isActive: map['is_active'] ?? true,
      defaultPickupAddress: map['default_pickup_address'],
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