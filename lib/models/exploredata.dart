// lib/models/exploredata.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class ExploreAdModel {
  final String id;
  final String title;
  final String requiredAmount;
  final DateTime? dateTime;
  final String description;
  final String expectQual;
  final String isAvailable;
  final String budget; // Added budget field

  ExploreAdModel({
    required this.id,
    required this.title,
    required this.requiredAmount,
    this.dateTime,
    required this.description,
    required this.expectQual,
    required this.isAvailable,
    required this.budget, // Added to constructor
  });

  // Factory constructor to create an ExploreAdModel from a Firestore document
  factory ExploreAdModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;

    return ExploreAdModel(
      id: doc.id,
      title: data['title'] ?? 'Untitled',
      requiredAmount: data['requiredAmount'] ?? 'Not specified',
      dateTime: data['dateTime'] != null
          ? (data['dateTime'] as Timestamp).toDate()
          : null,
      description: data['description'] ?? 'No description available',
      expectQual: data['expectQual'] ?? 'No requirements specified',
      isAvailable: data['isAvailable'] ?? 'Unknown',
      budget: data['budget'] ?? 'Not specified', // Added to fromFirestore
    );
  }

  // Convert to map for uploading to Firestore
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'requiredAmount': requiredAmount,
      'dateTime': dateTime != null ? Timestamp.fromDate(dateTime!) : null,
      'description': description,
      'expectQual': expectQual,
      'isAvailable': isAvailable,
      'budget': budget, // Added to toMap
    };
  }

  // Copy with method for easy updates
  ExploreAdModel copyWith({
    String? id,
    String? title,
    String? requiredAmount,
    DateTime? dateTime,
    String? description,
    String? expectQual,
    String? isAvailable,
    String? budget, // Added budget parameter
  }) {
    return ExploreAdModel(
      id: id ?? this.id,
      title: title ?? this.title,
      requiredAmount: requiredAmount ?? this.requiredAmount,
      dateTime: dateTime ?? this.dateTime,
      description: description ?? this.description,
      expectQual: expectQual ?? this.expectQual,
      isAvailable: isAvailable ?? this.isAvailable,
      budget: budget ?? this.budget, // Added to copyWith
    );
  }

  @override
  String toString() {
    return 'ExploreAdModel(id: $id, title: $title, requiredAmount: $requiredAmount, dateTime: $dateTime, description: $description, expectQual: $expectQual, isAvailable: $isAvailable, budget: $budget)'; // Added budget to toString
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ExploreAdModel &&
        other.id == id &&
        other.title == title &&
        other.requiredAmount == requiredAmount &&
        other.dateTime == dateTime &&
        other.description == description &&
        other.expectQual == expectQual &&
        other.isAvailable == isAvailable &&
        other.budget == budget; // Added budget to equality check
  }

  @override
  int get hashCode {
    return id.hashCode ^
    title.hashCode ^
    requiredAmount.hashCode ^
    dateTime.hashCode ^
    description.hashCode ^
    expectQual.hashCode ^
    isAvailable.hashCode ^
    budget.hashCode; // Added budget to hashCode
  }
}