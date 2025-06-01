class DashboardData {
  final String totalEarning;
  final String pending;
  final String reviewed;
  final String pendingPickup;
  final String completed;
  final String active;
  final String canceled;
  final String farmer_id;
  final String? price;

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

  // Numeric getters for chart compatibility
  double get totalEarningAsDouble => _parseDouble(totalEarning);
  double get priceAsDouble => _parseDouble(price ?? '0');
  int get pendingAsInt => _parseInt(pending);
  int get reviewedAsInt => _parseInt(reviewed);
  int get pendingPickupAsInt => _parseInt(pendingPickup);
  int get completedAsInt => _parseInt(completed);
  int get activeAsInt => _parseInt(active);
  int get canceledAsInt => _parseInt(canceled);

  // Helper methods for safe parsing
  static double _parseDouble(String value) {
    return double.tryParse(value) ?? 0.0;
  }

  static int _parseInt(String value) {
    return int.tryParse(value) ?? 0;
  }

  factory DashboardData.fromMap(Map<String, dynamic> map) {
    return DashboardData(
      totalEarning: map['totalEarning']?.toString() ?? '0',
      pending: map['pending']?.toString() ?? '0',
      reviewed: map['reviewed']?.toString() ?? '0',
      pendingPickup: map['pendingPickup']?.toString() ?? '0',
      completed: map['completed']?.toString() ?? '0',
      active: map['active']?.toString() ?? '0',
      canceled: map['canceled']?.toString() ?? '0',
      farmer_id: map['farmer_id']?.toString() ?? '',
      price: map['price']?.toString(),
    );
  }

  // Optionally add a toMap method if needed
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