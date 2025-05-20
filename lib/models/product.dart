class Product {
  final String name;
  final String imageUrl;
  final double price;
  final int discountPercentage;
  final bool isFavorite;

  Product({
    required this.name,
    required this.imageUrl,
    required this.price,
    this.discountPercentage = 0,
    this.isFavorite = false,
  });
}