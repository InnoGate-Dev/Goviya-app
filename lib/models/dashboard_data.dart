class DashboardData {
  final String totalEarning;
  final String pending;
  final String reviewed;
  final String pendingPickup;
  final String completed;
  final String active;
  final String canceled;
  final String farmer_id;

  DashboardData({
    required this.totalEarning,
    required this.pending,
    required this.reviewed,
    required this.pendingPickup,
    required this.completed,
    required this.active,
    required this.canceled,
    required this.farmer_id,
  });

  factory DashboardData.fromMap(Map<String, dynamic> map) {
    return DashboardData(
      totalEarning: map['totalEarning'] ?? '0',
      pending: map['pending'] ?? '0',
      reviewed: map['reviewed'] ?? '0',
      pendingPickup: map['pendingPickup'] ?? '0',
      completed: map['completed'] ?? '0',
      active: map['active'] ?? '0',
      canceled: map['canceled'] ?? '0',
      farmer_id: map['farmer_id'] ?? '',
    );
  }
}