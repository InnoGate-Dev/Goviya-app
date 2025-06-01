import 'package:cloud_firestore/cloud_firestore.dart';

class BankDetailService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<Map<String, dynamic>?> GetFarmerbankDetail(String farmerId) async {
    try {
      final querySnapshot = await FirebaseFirestore.instance
          .collection('bank_details')
          .where('farmer_id', isEqualTo: farmerId)
          .limit(1)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        // Return the first document's data if found
        return querySnapshot.docs.first.data();
      } else {
        // Return map with unavailable status if no documents found
        return {'status': 'unavailable'};
      }
    } catch (e) {
      print('Error fetching bank details: $e');
      return {'status': 'error', 'message': e.toString()};
    }
  }

  Future<bool> isFarmerBankDataAvailable(String farmerId) async {
    try {
      final docRef = FirebaseFirestore.instance.collection("bank_details").doc(farmerId);
      final docSnapshot = await docRef.get();
      return docSnapshot.exists;
    } catch (e) {
      // Log the error or handle it as needed
      throw Exception('Failed to check bank details: $e');
    }
  }
}