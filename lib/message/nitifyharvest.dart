import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:goviya_app/message/message.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:geolocator/geolocator.dart';
import '../component/getlocation.dart';
import '../firebase/firestore_service.dart';
import '../util/util.dart';

class NotifyHarvestScreen extends StatefulWidget {
  const NotifyHarvestScreen({Key? key}) : super(key: key);

  @override
  State<NotifyHarvestScreen> createState() => _NotifyHarvestScreenState();
}

Position? _currentPosition;

class _NotifyHarvestScreenState extends State<NotifyHarvestScreen> {
  final _formKey = GlobalKey<FormState>();
  final _notesController = TextEditingController();
  final _addressController = TextEditingController(); // Added separate controller for address
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  bool isLoading = true;
  String? userId;

  List<ProductItem> _products = [ProductItem()];

  void _addProduct() {
    setState(() {
      _products.add(ProductItem());
    });
  }

  void _removeProduct(int index) {
    if (_products.length > 1) {
      setState(() {
        _products[index].dispose();
        _products.removeAt(index);
      });
    }
  }

  Future<void> _setDefeultPickupAddress() async{
    String? userId = await getUserId();
    if(userId != null){
      //get user data
      //if default pick up address
      //set to text field
    }
  }

  Future<void> _loadUserId() async {
    try {
      String? id = await getUserId();
      setState(() {
        userId = id;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading user data: $e')),
      );
    }
  }

  Future<void> _submitForm() async {
    //get uid
    // final _firestoreService = FirestoreService();
    String? userId = await getUserId();
    if(userId != null){
      if (_formKey.currentState!.validate()) {
        // Validate that either address or current location is provided
        if (_addressController.text.trim().isEmpty && _currentPosition == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Please provide either an address or get current location'),
              backgroundColor: Colors.red,
            ),
          );
          return;
        }

        // Collect all product data
        final List<Map<String, dynamic>> productsData = _products.map((product) => {
          'productName': product.nameController.text,
          'amount': product.amountController.text,
        }).toList();

        // Prepare pickup location data
        Map<String, dynamic> pickupLocationData = {};

        if (_addressController.text.trim().isNotEmpty) {
          pickupLocationData['type'] = 'address';
          pickupLocationData['address'] = _addressController.text.trim();
        }

        if (_currentPosition != null) {
          pickupLocationData['type'] = _addressController.text.trim().isNotEmpty ? 'both' : 'coordinates';
          pickupLocationData['latitude'] = _currentPosition!.latitude;
          pickupLocationData['longitude'] = _currentPosition!.longitude;
          pickupLocationData['accuracy'] = _currentPosition!.accuracy;
        }

        try {
          //store data in firebase
          await firestore.collection("harvest_notification").doc().set({
            'products': productsData,
            'notes': _notesController.text.trim(),
            'pickup_location': pickupLocationData,
            'farmer_id': userId,
            'created_at': FieldValue.serverTimestamp(),
            'status': 'Pending',
            'isComplete':'false',
            'isActive':'true',
            'referenceNumber':'',
          });

          // Show success message
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Harvest notification submitted successfully!'),
              backgroundColor: Colors.green,
            ),
          );

          // Clear the form
          _clearForm();
          Navigator.of(context).push(
            MaterialPageRoute(builder: (context) => InformPage(uid: userId ?? '')),
          );
        } catch (e) {
          // Handle error
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error submitting notification: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('User not authenticated. Please login again.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _handleLocationObtained(Position? position) {
    setState(() {
      _currentPosition = position;
    });
    if (position != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Location obtained successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  void _clearForm() {
    _notesController.clear();
    _addressController.clear();
    setState(() {
      _currentPosition = null;
      // Reset products to single empty product
      for (var product in _products) {
        product.dispose();
      }
      _products = [ProductItem()];
    });
  }

  @override
  void dispose() {
    _notesController.dispose();
    _addressController.dispose();
    for (var product in _products) {
      product.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Notify Harvest',
          style: TextStyle(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Notify New Harvest',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Fill in the details about your harvest to notify buyers',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 32),

              // Products Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Products',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Product List
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _products.length,
                itemBuilder: (context, index) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(8),
                      color: Colors.grey.shade50,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Product ${index + 1}',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: Colors.black,
                              ),
                            ),
                            if (_products.length > 1)
                              IconButton(
                                onPressed: () => _removeProduct(index),
                                icon: const Icon(Icons.remove_circle, color: Colors.red),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                              ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Product Name
                        const Text(
                          'Product Name',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _products[index].nameController,
                          decoration: InputDecoration(
                            hintText: 'Enter product name',
                            hintStyle: const TextStyle(color: Colors.grey),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(color: Colors.grey),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(color: Colors.green),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter product name';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        // Amount in Kilograms
                        const Row(
                          children: [
                            Text(
                              'Amount',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: Colors.black,
                              ),
                            ),
                            SizedBox(width: 8),
                            Text(
                              '(Kilograms / count)',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _products[index].amountController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: InputDecoration(
                            hintText: 'Enter amount',
                            hintStyle: const TextStyle(color: Colors.grey),
                            suffixText: 'kg',
                            suffixStyle: const TextStyle(color: Colors.grey),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(color: Colors.grey),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(color: Colors.green),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter amount';
                            }
                            final number = double.tryParse(value);
                            if (number == null || number <= 0) {
                              return 'Please enter valid amount';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  );
                },
              ),

              TextButton.icon(
                onPressed: _addProduct,
                icon: const Icon(Icons.add, color: Color(0xFF5C8D69)),
                label: const Text(
                  'Add Product',
                  style: TextStyle(color: Color(0xFF5C8D69)),
                ),
              ),
              const SizedBox(height: 24),

              // Pickup Location Section
              const Text(
                'Set Pickup Location',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 16),

              // Address Input
              const Text(
                'Address or Default pickup location',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _addressController, // Using separate controller
                maxLines: 2,
                decoration: InputDecoration(
                  hintText: 'Add pick up location address',
                  hintStyle: const TextStyle(color: Colors.grey),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: Colors.grey),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: Colors.green),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              const Center(
                child: Text(
                  '-- OR --',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Current Location Section
              const Text(
                'Current Location',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 8),
              LocationButton(
                onLocationObtained: _handleLocationObtained,
              ),

              // Display current location status
              if (_currentPosition != null)
                Container(
                  margin: const EdgeInsets.only(top: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.green.shade200),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.check_circle, color: Colors.green.shade600, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Location obtained: ${_currentPosition!.latitude.toStringAsFixed(6)}, ${_currentPosition!.longitude.toStringAsFixed(6)}',
                          style: TextStyle(
                            color: Colors.green.shade700,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 24),

              // Notes Section
              const Text(
                'Notes (Optional)',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _notesController,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: 'Add any additional details about your harvest',
                  hintStyle: const TextStyle(color: Colors.grey),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: Colors.grey),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: Colors.green),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Submit Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _submitForm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF5C8D69),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Submit Harvest Notification',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class ProductItem {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController amountController = TextEditingController();

  void dispose() {
    nameController.dispose();
    amountController.dispose();
  }
}