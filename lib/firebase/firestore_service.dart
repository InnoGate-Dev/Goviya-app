import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:goviya_app/models/harvestNotification.dart';
import '../home/dashboard.dart';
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

  // New method to deactivate user account
  Future<void> deactivateUserAccount(String uid) async {
    try {
      await _db.collection('user_data').doc(uid).update({
        'is_active': false,
        'deactivated_at': FieldValue.serverTimestamp(),
        'deletion_scheduled_for': DateTime.now().add(const Duration(days: 30)),
      });
    } catch (e) {
      print('Error deactivating user account: $e');
      throw Exception('Failed to deactivate account');
    }
  }

  // New method to reactivate user account (for when user logs back in within 30 days)
  // Future<void> reactivateUserAccount(String uid) async {
  //   try {
  //     await _db.collection('user_data').doc(uid).update({
  //       'is_active': true,
  //       'deactivated_at': FieldValue.delete(),
  //       'deletion_scheduled_for': FieldValue.delete(),
  //     });
  //   } catch (e) {
  //     print('Error reactivating user account: $e');
  //     throw Exception('Failed to reactivate account');
  //   }
  // }

  // New method to check if user account is active
  Future<bool> isUserAccountActive(String uid) async {
    try {
      DocumentSnapshot doc = await _db.collection('user_data').doc(uid).get();
      if (doc.exists) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        return data['is_active'] == true;
      }
    } catch (e) {
      print('Error checking user account status: $e');
    }
    return false;
  }

  // New method to deactivate all harvest notifications for a user
  Future<void> deactivateUserHarvestNotifications(String uid) async {
    try {
      QuerySnapshot notifications = await _db
          .collection('harvest_notification')
          .where('farmer_id', isEqualTo: uid)
          .get();

      WriteBatch batch = _db.batch();
      for (QueryDocumentSnapshot doc in notifications.docs) {
        batch.update(doc.reference, {'isActive': 'false'});
      }
      await batch.commit();
    } catch (e) {
      print('Error deactivating harvest notifications: $e');
      throw Exception('Failed to deactivate harvest notifications');
    }
  }

  Future<dynamic> CheckIsUserActive(String user_id) async {
    try {
      // Get reference to the user document
      final userDoc = await FirebaseFirestore.instance
          .collection('user_data')
          .doc(user_id)
          .get();

      if (!userDoc.exists) {
        throw Exception('User not found');
      }

      final userData = userDoc.data();

      if (userData?['is_active'] == true) {
        return true;
      } else {
        return {
          'deactivated_at': userData?['deactivated_at'],
          'deletion_scheduled_for': userData?['deletion_scheduled_for'],
        };
      }
    } catch (e) {
      // You might want to handle different types of errors differently
      print('Error checking user activity: $e');
      rethrow; // Or return a specific error value if preferred
    }
  }

  Future<DashboardData?> getDashboardByFarmerId(String farmerId) async {
    try {
      final querySnapshot = await FirebaseFirestore.instance
          .collection('dashboards') // Your collection name
          .where('farmer_id', isEqualTo: farmerId)
          .limit(1)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        return DashboardData.fromMap(querySnapshot.docs.first.data());
      }
      return null;
    } catch (e) {
      print('Error fetching dashboard: $e');
      return null;
    }
  }
  // New method to reactivate all harvest notifications for a user
  Future<void> reactivateUserHarvestNotifications(String uid) async {
    try {
      QuerySnapshot notifications = await _db
          .collection('harvest_notification')
          .where('farmer_id', isEqualTo: uid)
          .get();

      WriteBatch batch = _db.batch();
      for (QueryDocumentSnapshot doc in notifications.docs) {
        batch.update(doc.reference, {'isActive': 'true'});
      }
      await batch.commit();
    } catch (e) {
      print('Error reactivating harvest notifications: $e');
      throw Exception('Failed to reactivate harvest notifications');
    }
  }

  // New method to log deletion reason
  Future<void> logDeletionReason(String uid, String reason) async {
    try {
      await _db.collection('deletion_logs').add({
        'user_id': uid,
        'reason': reason,
        'deleted_at': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error logging deletion reason: $e');
      // Don't throw error as this is not critical
    }
  }

  // New method to get users scheduled for deletion (for admin use)
  Future<List<Map<String, dynamic>>> getUsersScheduledForDeletion() async {
    try {
      QuerySnapshot querySnapshot = await _db
          .collection('user_data')
          .where('is_active', isEqualTo: false)
          .where('deletion_scheduled_for', isLessThan: DateTime.now())
          .get();

      return querySnapshot.docs.map((doc) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        data['uid'] = doc.id;
        return data;
      }).toList();
    } catch (e) {
      print('Error getting users scheduled for deletion: $e');
      return [];
    }
  }

  // New method to permanently delete user and all associated data
  Future<void> permanentlyDeleteUser(String uid) async {
    try {
      WriteBatch batch = _db.batch();

      // Delete user document
      batch.delete(_db.collection('user_data').doc(uid));

      // Delete all harvest notifications
      QuerySnapshot harvestNotifications = await _db
          .collection('harvest_notification')
          .where('farmer_id', isEqualTo: uid)
          .get();

      for (QueryDocumentSnapshot doc in harvestNotifications.docs) {
        batch.delete(doc.reference);
      }

      // Add other collections to delete as needed
      // For example, if you have posts, comments, etc.

      await batch.commit();
    } catch (e) {
      print('Error permanently deleting user: $e');
      throw Exception('Failed to permanently delete user');
    }
  }

  Future<void> updateHarvestNotificationStatus(String docId, Map<String, dynamic> updates) async {
    await FirebaseFirestore.instance
        .collection('harvest_notification')
        .doc(docId)
        .update(updates);
  }

}