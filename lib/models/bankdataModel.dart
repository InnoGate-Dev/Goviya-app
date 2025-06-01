import 'package:cloud_firestore/cloud_firestore.dart';

class BankDataModel {
  final String bankname;
  final String bankBranch;
  final String accountHolder;
  final String farmer_Id;
  final String bankAccountNumber; // Added bank account number

  BankDataModel({
    required this.accountHolder,
    required this.bankname,
    required this.bankBranch,
    required this.farmer_Id,
    required this.bankAccountNumber, // Added to constructor
  });

  /// Creates a BankDataModel instance from a Firestore document snapshot.
  factory BankDataModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final Map<String, dynamic>? data = doc.data();
    return BankDataModel(
      bankname: data?['bankName'] as String? ?? 'not-mentioned',
      accountHolder: data?['accountHolder'] as String? ?? 'not-mentioned',
      bankBranch: data?['bankBranch'] as String? ?? 'not-mentioned',
      farmer_Id: data?['farmer_id'] as String? ?? 'unavailable',
      bankAccountNumber: data?['bankAccountNumber'] as String? ?? 'not-provided', // Added field from Firestore
    );
  }

  /// Converts the BankDataModel instance to a Map, suitable for Firestore.
  Map<String, dynamic> toMap() {
    return {
      'accountHolder': accountHolder,
      'bankName': bankname, // Consistent key name
      'bankBranch': bankBranch, // Consistent key name
      'farmer_id': farmer_Id,
      'bankAccountNumber': bankAccountNumber, // Added field to map
    };
  }

  /// Creates a copy of this BankDataModel instance with optional new values.
  BankDataModel copyWith({
    String? bankname,
    String? accountHolder,
    String? bankBranch,
    String? farmer_Id,
    String? bankAccountNumber, // Added to copyWith
  }) {
    return BankDataModel(
      accountHolder: accountHolder ?? this.accountHolder,
      bankname: bankname ?? this.bankname,
      bankBranch: bankBranch ?? this.bankBranch,
      farmer_Id: farmer_Id ?? this.farmer_Id,
      bankAccountNumber: bankAccountNumber ?? this.bankAccountNumber, // Added to copyWith logic
    );
  }

  @override
  String toString() {
    return 'BankDataModel(bankname: $bankname, bankBranch: $bankBranch, accountHolder: $accountHolder, farmer_Id: $farmer_Id, bankAccountNumber: $bankAccountNumber)'; // Added to toString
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
        other.farmer_Id == farmer_Id &&
        other.bankAccountNumber == bankAccountNumber; // Added to equality check
  }

  @override
  int get hashCode {
    // A common way to combine hash codes of multiple fields.
    return bankname.hashCode ^
    bankBranch.hashCode ^
    accountHolder.hashCode ^
    farmer_Id.hashCode ^
    bankAccountNumber.hashCode; // Added to hashCode calculation
  }
}
