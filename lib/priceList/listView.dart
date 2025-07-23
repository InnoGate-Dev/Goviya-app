import 'package:flutter/material.dart';

// Model class for Product
class Product {
  final String name;
  final double price;
  final String imageUrl;
  final String unit;

  Product({
    required this.name,
    required this.price,
    required this.imageUrl,
    required this.unit,
  });
}

class productListWidget extends StatelessWidget {
  final List<Product> products;
  final Function(Product)? onProductTap;

  const productListWidget({
    Key? key,
    required this.products,
    this.onProductTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: products.length,
      itemBuilder: (context, index) {
        final product = products[index];
        return ProductListItem(
          product: product,
          onTap: () => onProductTap?.call(product),
        );
      },
    );
  }
}

class ProductListItem extends StatelessWidget {
  final Product product;
  final VoidCallback? onTap;

  const ProductListItem({
    Key? key,
    required this.product,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Product Image
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  product.imageUrl,
                  width: 60,
                  height: 60,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.image_not_supported,
                        color: Colors.grey,
                        size: 24,
                      ),
                    );
                  },
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Center(
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(width: 16),

              // Product Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Per ${product.unit}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),

              // Price
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '\$${product.price.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.green[50],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.green[200]!),
                    ),
                    child: Text(
                      'Fresh',
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.green[700],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Example usage widget
class VegetableListPage extends StatelessWidget {
  const VegetableListPage({Key? key}) : super(key: key);

  // Sample data
  List<Product> get sampleProducts => [
    Product(
      name: 'Fresh Tomatoes',
      price: 2.99,
      imageUrl: 'https://images.unsplash.com/photo-1546470427-227999634213?w=400',
      unit: 'kg',
    ),
    Product(
      name: 'Organic Carrots',
      price: 1.99,
      imageUrl: 'https://images.unsplash.com/photo-1445282768818-728615cc910a?w=400',
      unit: 'kg',
    ),
    Product(
      name: 'Green Broccoli',
      price: 3.49,
      imageUrl: 'https://images.unsplash.com/photo-1459411621453-7b03977f4bfc?w=400',
      unit: 'piece',
    ),
    Product(
      name: 'Fresh Spinach',
      price: 2.49,
      imageUrl: 'https://images.unsplash.com/photo-1576045057995-568f588f82fb?w=400',
      unit: 'bunch',
    ),
    Product(
      name: 'Red Bell Peppers',
      price: 4.99,
      imageUrl: 'https://images.unsplash.com/photo-1563565375-f3fdfdbefa83?w=400',
      unit: 'kg',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Fresh Vegetables'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: productListWidget(
        products: sampleProducts,
        onProductTap: (product) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Tapped on ${product.name}'),
              duration: const Duration(seconds: 1),
            ),
          );
        },
      ),
    );
  }
}