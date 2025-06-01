import 'package:cloud_firestore/cloud_firestore.dart';

class BankDataModel {
  final String bankName;
  final String bankBranch;
  final String accountHolder;
  final String farmerId; 
  final String bankAccountNumber;
  static const String notSpecified = 'Not Specified'; 

  const BankDataModel({
    required this.bankName,
    required this.bankBranch,
    required this.accountHolder,
    required this.farmerId,
    required this.bankAccountNumber,
  });

  factory BankDataModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc, {
    String fallback = 'Not Specified',
  }) {
    final data = doc.data();
    return BankDataModel(
      bankName: data?['bankName'] as String? ?? fallback,
      bankBranch: data?['bankBranch'] as String? ?? fallback,
      accountHolder: data?['accountHolder'] as String? ?? fallback,
      farmerId: data?['farmer_id'] as String? ?? fallback,
      bankAccountNumber: data?['bankAccountNumber'] as String? ?? fallback,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'bankName': bankName,
      'bankBranch': bankBranch,
      'accountHolder': accountHolder,
      'farmer_id': farmerId, // Keep snake_case for Firestore field name
      'bankAccountNumber': bankAccountNumber,
    };
  }

  BankDataModel copyWith({
    String? bankName,
    String? bankBranch,
    String? accountHolder,
    String? farmerId,
    String? bankAccountNumber,
  }) {
    return BankDataModel(
      bankName: bankName ?? this.bankName,
      bankBranch: bankBranch ?? this.bankBranch,
      accountHolder: accountHolder ?? this.accountHolder,
      farmerId: farmerId ?? this.farmerId,
      bankAccountNumber: bankAccountNumber ?? this.bankAccountNumber,
    );
  }

  @override
  String toString() {
    return 'BankDataModel('
        'bankName: $bankName, '
        'bankBranch: $bankBranch, '
        'accountHolder: $accountHolder, '
        'farmerId: $farmerId, '
        'bankAccountNumber: $bankAccountNumber)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    
    return other is BankDataModel &&
        other.runtimeType == runtimeType &&
        other.bankName == bankName &&
        other.bankBranch == bankBranch &&
        other.accountHolder == accountHolder &&
        other.farmerId == farmerId &&
        other.bankAccountNumber == bankAccountNumber;
  }

  @override
  int get hashCode =>
      bankName.hashCode ^
      bankBranch.hashCode ^
      accountHolder.hashCode ^
      farmerId.hashCode ^
      bankAccountNumber.hashCode;
}