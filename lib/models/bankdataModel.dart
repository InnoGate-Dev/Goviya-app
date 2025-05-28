import 'package:cloud_firestore/cloud_firestore.dart';

class BankDataModel {
  final String bankname;
  final String bankBranch;
  final String accountHolder;
  final String farmer_Id;

  BankDataModel({
    required this.accountHolder,
    required this.bankname,
    required this.bankBranch,
    required this.farmer_Id,
  });

  /// Creates a BankDataModel instance from a Firestore document snapshot.
  factory BankDataModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final Map<String, dynamic>? data = doc.data();
    return BankDataModel(
      // Using consistent key names as in toMap and providing default values.
      bankname: data?['bankName'] as String? ?? 'not-mentioned',
      accountHolder: data?['accountHolder'] as String? ?? 'not-mentioned', // Corrected key from 'holdername'
      bankBranch: data?['bankBranch'] as String? ?? 'not-mentioned',
      farmer_Id: data?['farmer_id'] as String? ?? 'unavailable',
    );
  }

  /// Converts the BankDataModel instance to a Map, suitable for Firestore.
  Map<String, dynamic> toMap() {
    return {
      'accountHolder': accountHolder,
      'bankName': bankname, // Consistent key name
      'bankBranch': bankBranch, // Consistent key name
      'farmer_id': farmer_Id,
    };
  }

  BankDataModel copyWith({
    String? bankname, // Parameter name matches class field
    String? accountHolder,
    String? bankBranch, // Parameter name matches class field
    String? farmer_Id,  // Parameter name matches class field
  }) {
    return BankDataModel(
      accountHolder: accountHolder ?? this.accountHolder,
      bankname: bankname ?? this.bankname,
      bankBranch: bankBranch ?? this.bankBranch,
      farmer_Id: farmer_Id ?? this.farmer_Id,
    );
  }

  @override
  String toString() {
    return 'BankDataModel(bankname: $bankname, bankBranch: $bankBranch, accountHolder: $accountHolder, farmer_Id: $farmer_Id)';
  }

  // When overriding ==, you must also override hashCode.
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true; // If they are the same instance, they are equal.

    // Check if the other object is of the same type and not null.
    return other is BankDataModel &&
        other.bankname == bankname &&
        other.bankBranch == bankBranch &&
        other.accountHolder == accountHolder &&
        other.farmer_Id == farmer_Id;
  }

  @override
  int get hashCode {
    // A common way to combine hash codes of multiple fields.
    return bankname.hashCode ^
    bankBranch.hashCode ^
    accountHolder.hashCode ^
    farmer_Id.hashCode;
  }
}
