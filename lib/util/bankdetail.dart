import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../models/bankdataModel.dart';


class ManageBankDetails {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Firestore collection name
  static const String _collectionPath = 'bank_details';

  /// Loads bank data for a given user ID (uid).
  /// Returns BankDataModel if found, otherwise null.
  Future<BankDataModel?> loadUserBankData(String uid, BuildContext context) async {
    try {
      DocumentSnapshot<Map<String, dynamic>> docSnapshot =
      await _firestore.collection(_collectionPath).doc(uid).get();

      if (docSnapshot.exists) {
        return BankDataModel.fromFirestore(docSnapshot);
      } else {
        // No data found for this user
        return null;
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading bank data: $e')),
        );
      }
      return null;
    }
  }

  /// Updates bank details for a given user ID (uid).
  /// [data] should be a map obtained from BankDataModel.toMap().
  Future<void> updateUserBankDetails(String uid, Map<String, dynamic> data, BuildContext context) async {
    try {
      await _firestore.collection(_collectionPath).doc(uid).set(data, SetOptions(merge: true));
      // Using merge:true to update fields or create the document if it doesn't exist.
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error updating bank details: $e')),
        );
      }
      // Rethrow the error if you want the caller to handle it as well
      // throw;
    }
  }

  /// Checks if bank data is available for a given user ID (uid).
  Future<bool> checkBankDataAvailability(String uid, BuildContext context) async {
    try {
      DocumentSnapshot docSnapshot =
      await _firestore.collection(_collectionPath).doc(uid).get();
      return docSnapshot.exists;
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error checking bank data: $e')),
        );
      }
      return false;
    }
  }
}
