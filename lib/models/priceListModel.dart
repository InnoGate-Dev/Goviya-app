import 'package:cloud_firestore/cloud_firestore.dart';

class priceModel {
  final String id;
  final String name;
  final String price;

  priceModel({required this.id, required this.name, required this.price});

  // Create priceModel from Firestore document snapshot
  static priceModel fromSnapshot(
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data();
    return priceModel(
      id: doc.id,
      name: data['name'] ?? '',
      price: data['price'] ?? '',
    );
  }

  // toString method for debugging
  @override
  String toString() {
    return 'priceModel{id: $id, name: $name, price: $price}';
  }
}
