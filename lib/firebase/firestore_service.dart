import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:goviya_app/models/harvestNotification.dart';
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

  Future<HarvestNotificationModel?> getHarvestNotificationsByUser(
    String uid,
  ) async {
    try {
      DocumentSnapshot doc =
          await _db.collection('harvest_notification').doc(uid).get();
      if (doc.exists) {
        return HarvestNotificationModel.fromMap(
          doc.data() as Map<String, dynamic>,
          uid,
        );
      }
    } catch (e) {
      // Log error: cannot retrieve the data
      print("Error : cannot retrieve the data: $e");
    }
    return null;
  }
}
