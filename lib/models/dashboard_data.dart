class DashboardData {
  final double totalEarning;
  final int pending;
  final int reviewed;
  final int pendingPickup;
  final int completed;
  final int active;
  final int canceled;
  final String farmer_id;
  final double? price; // price can be nullable and should be a double

  DashboardData({
    required this.totalEarning,
    required this.pending,
    required this.reviewed,
    required this.pendingPickup,
    required this.completed,
    required this.active,
    required this.canceled,
    required this.farmer_id,
    this.price,
  });

  // Helper methods for safe parsing from dynamic (used in fromMap)
  static double _parseDouble(dynamic value) {
    if (value is num) {
      return value.toDouble();
    }
    return double.tryParse(value?.toString() ?? '') ?? 0.0;
  }

  static int _parseInt(dynamic value) {
    if (value is num) {
      return value.toInt();
    }
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  factory DashboardData.fromMap(Map<String, dynamic> map) {
    return DashboardData(
      totalEarning: _parseDouble(map['totalEarning']),
      pending: _parseInt(map['pending']),
      reviewed: _parseInt(map['reviewed']),
      pendingPickup: _parseInt(map['pendingPickup']),
      completed: _parseInt(map['completed']),
      active: _parseInt(map['active']),
      canceled: _parseInt(map['canceled']),
      farmer_id: map['farmer_id']?.toString() ?? '',
      price: map['price'] != null ? _parseDouble(map['price']) : null,
    );
  }

  // toMap method is still useful for serialization
  Map<String, dynamic> toMap() {
    return {
      'totalEarning': totalEarning,
      'pending': pending,
      'reviewed': reviewed,
      'pendingPickup': pendingPickup,
      'completed': completed,
      'active': active,
      'canceled': canceled,
      'farmer_id': farmer_id,
      'price': price,
    };
  }

}