import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user.dart';
import '../models/dashboard_data.dart';

class FirestoreDashService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Fetch user data by ID
  Future<UserModel?> getUser(String userId) async {
    try {
      DocumentSnapshot doc = await _db.collection('users').doc(userId).get();
      if (doc.exists) {
        return UserModel.fromMap(doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      throw Exception('Error fetching user: $e');
    }
  }

  Future<double> calTotalEarning(String farmerId) async {
    try {
      final querySnapshot = await _db
          .collection('harvest_notification')
          .where('farmer_id', isEqualTo: farmerId)
          .where('status', isEqualTo: 'completed')
          .where('isActive', isEqualTo: true)
          .get();

      double totalEarning = 0.0;
      for (var doc in querySnapshot.docs) {
        final data = doc.data();
        if (data.containsKey('price') && data['price'] != null) {
          try {
            // Parse the string price to double
            final price = double.tryParse(data['price'].toString()) ?? 0.0;
            totalEarning += price;
          } catch (e) {
            print('Error parsing price in document ${doc.id}: $e');
          }
        } else {
          print('Warning: Document ${doc.id} does not have a valid "price" field.');
        }
      }
      return totalEarning; // Returns string with 2 decimal places
    } catch (e) {
      throw Exception('Error calculating total earning: $e');
    }
  }

  // Fetch dashboard data by farmer ID
  Future<DashboardData?> getDashboardByFarmerId(String farmerId) async {
    try {
      // Query counts for each status
      final pendingCount = await _db
          .collection('harvest_notification')
          .where('farmer_id', isEqualTo: farmerId)
          .where('status', isEqualTo: 'Pending')
          .where('isActive', isEqualTo: 'true')
          .count()
          .get();

      final reviewedCount = await _db
          .collection('harvest_notification')
          .where('farmer_id', isEqualTo: farmerId)
          .where('status', isEqualTo: 'reviewed')
          .where('isActive', isEqualTo: 'true')
          .count()
          .get();

      final pendingPickupCount = await _db
          .collection('harvest_notification')
          .where('farmer_id', isEqualTo: farmerId)
          .where('status', isEqualTo: 'pending_pickup')
          .where('isActive', isEqualTo: 'true')
          .count()
          .get();

      final completedCount = await _db
          .collection('harvest_notification')
          .where('farmer_id', isEqualTo: farmerId)
          .where('status', isEqualTo: 'completed')
          .where('isActive', isEqualTo: 'true')
          .count()
          .get();

      final activeCount = await _db
          .collection('harvest_notification')
          .where('farmer_id', isEqualTo: farmerId)
          .where('isActive', isEqualTo: 'true')
          .count()
          .get();

      final canceledCount = await _db
          .collection('harvest_notification')
          .where('farmer_id', isEqualTo: farmerId)
          .where('isActive', isEqualTo: false)
          .count()
          .get();

      // Calculate total count
      final totalCount = activeCount.count! + canceledCount.count!;

      return DashboardData(
        totalEarning: totalCount.toString(),
        pending: pendingCount.count.toString(),
        reviewed: reviewedCount.count.toString(),
        pendingPickup: pendingPickupCount.count.toString(),
        completed: completedCount.count.toString(),
        active: activeCount.count.toString(),
        canceled: canceledCount.count.toString(),
        farmer_id: farmerId,
      );
    } catch (e) {
      throw Exception('Error fetching dashboard data: $e');
    }
  }
}