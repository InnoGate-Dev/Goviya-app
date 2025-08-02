import 'package:flutter/material.dart';
import 'package:goviya_app/component/floatnavbar.dart';

class PriceList extends StatelessWidget {
  const PriceList({super.key});

  // Agricultural products data - replace with your actual data source
  final List<Map<String, dynamic>> products = const [
    {'name': 'Carrot', 'price': '\$2.50', 'unit': 'per kg', 'icon': Icons.eco},
    {
      'name': 'Tomato',
      'price': '\$3.20',
      'unit': 'per kg',
      'icon': Icons.local_florist,
    },
    {
      'name': 'Potato',
      'price': '\$1.80',
      'unit': 'per kg',
      'icon': Icons.grass,
    },
    {'name': 'Onion', 'price': '\$2.10', 'unit': 'per kg', 'icon': Icons.eco},
    {
      'name': 'Cabbage',
      'price': '\$1.95',
      'unit': 'per kg',
      'icon': Icons.local_florist,
    },
    {
      'name': 'Bell Pepper',
      'price': '\$4.50',
      'unit': 'per kg',
      'icon': Icons.eco,
    },
    {
      'name': 'Cucumber',
      'price': '\$2.80',
      'unit': 'per kg',
      'icon': Icons.grass,
    },
    {
      'name': 'Lettuce',
      'price': '\$3.00',
      'unit': 'per bunch',
      'icon': Icons.local_florist,
    },
    {
      'name': 'Spinach',
      'price': '\$2.75',
      'unit': 'per bunch',
      'icon': Icons.eco,
    },
    {
      'name': 'Broccoli',
      'price': '\$3.80',
      'unit': 'per kg',
      'icon': Icons.grass,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Fresh Produce Prices',
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 20),
        ),
        automaticallyImplyLeading: false,
        backgroundColor: Colors.green.shade600,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      backgroundColor: Colors.green.shade50,
      body: Column(
        children: [
          // Header section
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(
                top: BorderSide(color: Colors.green.shade200, width: 1),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.info_outline,
                  color: Colors.green.shade600,
                  size: 16,
                ),
                const SizedBox(width: 8),
                Text(
                  'Prices updated daily • Fresh from farm',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.green.shade700,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),

          // Products list
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: products.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final product = products[index];
                return Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.green.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                    border: Border.all(color: Colors.green.shade100, width: 1),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 16,
                    ),
                    leading: Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.green.shade400,
                            Colors.green.shade600,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(
                        product['icon'],
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                    title: Text(
                      product['name']!,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Colors.black87,
                      ),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        product['unit']!,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.orange.shade400,
                            Colors.orange.shade600,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(25),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.orange.withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Text(
                        product['price']!,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    onTap: () {
                      // Handle product tap if needed
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Row(
                            children: [
                              Icon(
                                product['icon'],
                                color: Colors.white,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '${product['name']} - ${product['price']} ${product['unit']}',
                              ),
                            ],
                          ),
                          backgroundColor: Colors.green.shade600,
                          duration: const Duration(seconds: 2),
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),

          // Footer section
          NavBar(currentIndex: 3),
        ],
      ),
    );
  }
}
