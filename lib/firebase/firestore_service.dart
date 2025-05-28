import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:goviya_app/models/harvestNotification.dart';
//import '../models/exploredata.dart';
import '../models/user.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<UserModel?> getUser(String uid) async {
    try {
      DocumentSnapshot doc = await _db.collection('user_data').doc(uid).get();
      if (doc.exists) {
        return UserModel.fromMap(doc.data() as Map<String, dynamic>);
      }
    } catch (e) {
      print('Error fetching user: $e');
    }
    return null;
  }

  Future<void> updateUser(String uid, UserModel user) async {
    try {
      await _db.collection('user_data').doc(uid).update(user.toMap());
    } catch (e) {
      print('Error updating user: $e');
    }
  }

  Future<List<HarvestNotificationModel>> getHarvestNotificationsByUser(
      String uid,
      ) async {
    try {
      QuerySnapshot querySnapshot = await _db
          .collection('harvest_notification')
          .where('farmer_id', isEqualTo: uid)
          .where('isActive', isEqualTo: 'true')
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        // Convert all matching documents to HarvestNotificationModel
        return querySnapshot.docs.map((doc) {
          return HarvestNotificationModel.fromMap(
            doc.data() as Map<String, dynamic>,
            doc.id,  // Using the actual document ID
          );
        }).toList();
      }
    } catch (e) {
      // Log error: cannot retrieve the data
      print("Error : cannot retrieve the data: $e");
    }
    // Return empty list if no documents found or error occurs
    return [];
  }

}

