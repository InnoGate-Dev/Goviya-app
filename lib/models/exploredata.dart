
import 'package:cloud_firestore/cloud_firestore.dart';

class ExploreAdModel {
  final String id;
  final String title;
  final String requiredAmount;
  final DateTime? dateTime;
  final String description;
  final String expectQual;
  final String isAvailable;

  ExploreAdModel({
    required this.id,
    required this.title,
    required this.requiredAmount,
    required this.dateTime,
    required this.description,
    required this.expectQual,
    required this.isAvailable,
  });

  // Factory constructor to create an ExploreAdModel from a Firestore document
  factory ExploreAdModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;

    return ExploreAdModel(
      id: doc.id,
      title: data['title'] ?? '',
      requiredAmount: data['requiredAmount'] ?? '',
      dateTime: data['dateTime']?.toDate(),
      description: data['description'] ?? '',
      expectQual: data['expectQual'] ?? '',
      isAvailable: data['isAvailable'] ?? '',
    );
  }

  // Convert to map for uploading to Firestore
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'requiredAmount': requiredAmount,
      'dateTime': dateTime,
      'description': description,
      'expectQual': expectQual,
      'isAvailable': isAvailable,
    };
  }
}