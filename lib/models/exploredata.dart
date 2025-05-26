class ExploreSection {
  final String topic;
  final String note;
  final String expectedQuality;
  final String requiredAmount;

  ExploreSection({
    required this.topic,
    required this.note,
    required this.expectedQuality,
    required this.requiredAmount,
  });

  factory ExploreSection.fromJson(Map<String, dynamic> json) {
    return ExploreSection(
      topic: json['topic'],
      note: json['note'],
      expectedQuality: json['expectedQuality'],
      requiredAmount: json['requiredAmount'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'topic': topic,
      'note': note,
      'expectedQuality': expectedQuality,
      'requiredAmount': requiredAmount,
    };
  }
}