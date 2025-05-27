class Dashboard {
  final String totalProductNumber;
  final String totalComplete;
  final String pendingPickup;
  final String totalEarning;

  Dashboard({
    required this.totalProductNumber,
    required this.totalComplete,
    required this.pendingPickup,
    required this.totalEarning,
  });

  factory Dashboard.fromJson(Map<String, dynamic> json) {
    return Dashboard(
      totalProductNumber: json['Totalproductnumber'] ?? json['totalProductNumber'] ?? '0',
      totalComplete: json['totalcComplete'] ?? json['totalComplete'] ?? '0',
      pendingPickup: json['pendingPickup'] ?? '0',
      totalEarning: json['TotalEarning'] ?? json['totalEarning'] ?? '0',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'totalProductNumber': totalProductNumber,
      'totalComplete': totalComplete,
      'pendingPickup': pendingPickup,
      'totalEarning': totalEarning,
    };
  }
}