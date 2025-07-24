// Example usage widget
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../component/floatnavbar.dart';
import '../component/prodictlist.dart';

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
        title: const Text('Product Price',style: TextStyle(fontWeight: FontWeight.bold),),
        // backgroundColor: Colors.green,
        // foregroundColor: Colors.white,
      ),
      body:Stack(
        children: [
          productListWidget(
            products: sampleProducts,
          ),
          const NavBar(currentIndex: 4),
        ],
      )
    );
  }
}