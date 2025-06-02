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
            // Ensure proper parsing. If 'price' in Firestore is already a number,
            // you might not need toString() first. dynamic handles both.
            final price = (data['price'] is num)
                ? (data['price'] as num).toDouble()
                : double.tryParse(data['price'].toString()) ?? 0.0;
            totalEarning += price;
          } catch (e) {
            print('Error parsing price in document ${doc.id}: $e');
          }
        } else {
          print('Warning: Document ${doc.id} does not have a valid "price" field.');
        }
      }
      return totalEarning;
    } catch (e) {
      throw Exception('Error calculating total earning: $e');
    }
  }

  // Fetch dashboard data by farmer ID
  Future<DashboardData?> getDashboardByFarmerId(String farmerId) async {
    try {
      // Fetch total earning first
      final totalEarning = await calTotalEarning(farmerId);

      // Query counts for each status
      // Note: Firestore count() returns an int, so we can use it directly
      final pendingCount = await _db
          .collection('harvest_notification')
          .where('farmer_id', isEqualTo: farmerId)
          .where('status', isEqualTo: 'Pending')
          .where('isActive', isEqualTo: true) // Assuming 'isActive' is boolean now based on other code
          .count()
          .get();

      final reviewedCount = await _db
          .collection('harvest_notification')
          .where('farmer_id', isEqualTo: farmerId)
          .where('status', isEqualTo: 'reviewed')
          .where('isActive', isEqualTo: true)
          .count()
          .get();

      final pendingPickupCount = await _db
          .collection('harvest_notification')
          .where('farmer_id', isEqualTo: farmerId)
          .where('status', isEqualTo: 'pending_pickup')
          .where('isActive', isEqualTo: true)
          .count()
          .get();

      final completedCount = await _db
          .collection('harvest_notification')
          .where('farmer_id', isEqualTo: farmerId)
          .where('status', isEqualTo: 'completed')
          .where('isActive', isEqualTo: true)
          .count()
          .get();

      final activeCount = await _db
          .collection('harvest_notification')
          .where('farmer_id', isEqualTo: farmerId)
          .where('isActive', isEqualTo: true)
          .count()
          .get();

      final canceledCount = await _db
          .collection('harvest_notification')
          .where('farmer_id', isEqualTo: farmerId)
          .where('isActive', isEqualTo: false)
          .count()
          .get();

      // The count property directly gives an int
      return DashboardData(
        totalEarning: totalEarning, // Directly use the double result
        pending: pendingCount.count!,
        reviewed: reviewedCount.count!,
        pendingPickup: pendingPickupCount.count!,
        completed: completedCount.count!,
        active: activeCount.count!,
        canceled: canceledCount.count!,
        farmer_id: farmerId,
        price: null, // Or fetch a relevant price if it corresponds to the dashboard context
      );
    } catch (e) {
      throw Exception('Error fetching dashboard data: $e');
    }
  }
}