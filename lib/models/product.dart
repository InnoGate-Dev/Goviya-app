class Plant {
  final String id;
  final String name;
  final String size;
  final String description;
  final String imagePath;
  final bool isScheduled;
  final bool isFavorite;

  Plant({
    required this.id,
    required this.name,
    required this.size,
    required this.description,
    required this.imagePath,
    this.isScheduled = false,
    this.isFavorite = false,
  });

  Plant copyWith({
    String? id,
    String? name,
    String? size,
    String? description,
    String? imagePath,
    bool? isScheduled,
    bool? isFavorite,
  }) {
    return Plant(
      id: id ?? this.id,
      name: name ?? this.name,
      size: size ?? this.size,
      description: description ?? this.description,
      imagePath: imagePath ?? this.imagePath,
      isScheduled: isScheduled ?? this.isScheduled,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}