import 'package:cloud_firestore/cloud_firestore.dart';

class Dashboard {
  final String totalEarning;
  final String readytopickup;
  final String pendingRequest;
  final String handOverd;
  final String farmer_id;

  Dashboard({
    required this.totalEarning,
    required this.readytopickup,
    required this.pendingRequest,
    required this.handOverd,
    required this.farmer_id,
  });

  // Convert to Map
  Map<String, dynamic> toMap() {
    return {
      'totalEarning': totalEarning,
      'readytopickup': readytopickup,
      'pendingRequest': pendingRequest,
      'handOverd': handOverd,
      'farmer_id': farmer_id,
    };
  }

  // Create from Map
  factory Dashboard.fromMap(Map<String, dynamic> map) {
    return Dashboard(
      totalEarning: map['totalEarning']?.toString() ?? '0',
      readytopickup: map['readytopickup']?.toString() ?? '0',
      pendingRequest: map['pendingRequest']?.toString() ?? '0',
      handOverd: map['handOverd']?.toString() ?? '0',
      farmer_id: map['farmer_id']?.toString() ?? '',
    );
  }

  // Fetch dashboard data by farmer_id
  static Future<Dashboard?> getDashboardByFarmerId(String farmerId) async {
    try {
      final querySnapshot = await FirebaseFirestore.instance
          .collection('dashboard_data') // Your collection name
          .where('farmer_id', isEqualTo: farmerId)
          .limit(1)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        return Dashboard.fromMap(querySnapshot.docs.first.data());
      }
      return null;
    } catch (e) {
      print('Error fetching dashboard: $e');
      return null;
    }
  }
}