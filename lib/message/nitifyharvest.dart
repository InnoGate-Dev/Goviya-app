import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:goviya_app/message/message.dart';
import 'package:geolocator/geolocator.dart';
import '../component/getlocation.dart';
import '../firebase/firestore_service.dart';
import '../models/user.dart';
import '../notification_service.dart';
import '../util/util.dart';

// Define types for our data structures
typedef ProductData = Map<String, dynamic>;
typedef PickupLocationData = Map<String, dynamic>;
typedef Coordinates = Map<String, double>;

class NotifyHarvestScreen extends StatefulWidget {
  const NotifyHarvestScreen({Key? key}) : super(key: key);

  @override
  State<NotifyHarvestScreen> createState() => _NotifyHarvestScreenState();
}

Position? _currentPosition;

class _NotifyHarvestScreenState extends State<NotifyHarvestScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _notesController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final FirestoreService _firestoreService = FirestoreService();

  bool isLoading = true;
  String? userId;

  // Pickup location state variables
  bool _useAddressAsPickup = false;
  bool _hasDefaultAddress = false;
  bool _hasDefaultLocation = false;
  String? _defaultAddress;
  Position? _defaultLocation;
  String _pickupLocationType = ''; // 'address', 'coordinates', or 'none'

  List<ProductItem> _products = [ProductItem()];

  @override
  void initState() {
    super.initState();
    _loadUserId();
  }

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

  Future<void> _setDefaultPickupAddress() async {
    final String? id = await getUserId();
    if (id != null) {
      final UserModel? user = await _firestoreService.getUser(id);
      if (user != null && mounted) {
        setState(() {
          // Check for default pickup address first
          if (user.defaultPickupAddress != null && user.defaultPickupAddress!.isNotEmpty) {
            _defaultAddress = user.defaultPickupAddress!;
            _hasDefaultAddress = true;
          }
          // Fallback to user's main address
          else if (user.address.isNotEmpty) {
            _defaultAddress = user.address;
            _hasDefaultAddress = true;
          }

          // Check for default pickup location (coordinates)
          if (user.pickupLocation != null &&
              user.pickupLocation!['latitude'] != null &&
              user.pickupLocation!['longitude'] != null) {
            _defaultLocation = Position(
              latitude: (user.pickupLocation!['latitude'] as num).toDouble(),
              longitude: (user.pickupLocation!['longitude'] as num).toDouble(),
              timestamp: DateTime.now(),
              accuracy: 0.0,
              altitude: 0.0,
              heading: 0.0,
              speed: 0.0,
              speedAccuracy: 0.0,
              altitudeAccuracy: 0.0,
              headingAccuracy: 0.0,
            );
            _hasDefaultLocation = true;
            // If user has default location, set it as current
            _currentPosition = _defaultLocation;
            _pickupLocationType = 'coordinates';
          }
          // If no default location but has default address, set address
          else if (_hasDefaultAddress) {
            _addressController.text = _defaultAddress!;
            _pickupLocationType = 'address';
          }
        });
      }
    }
  }

  Future<void> _loadUserId() async {
    try {
      final String? id = await getUserId();
      setState(() {
        userId = id;
        isLoading = false;
      });

      // Load default pickup location after getting userId
      await _setDefaultPickupAddress();
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading user data: $e')),
      );
    }
  }

  void _onAddressChanged(String value) {
    setState(() {
      if (value.trim().isNotEmpty && !_useAddressAsPickup) {
        _pickupLocationType = 'address';
        // Clear current location if manually entering address
        if (_currentPosition != null && !_hasDefaultLocation) {
          _currentPosition = null;
        }
      } else if (value.trim().isEmpty && _currentPosition == null && !_useAddressAsPickup) {
        _pickupLocationType = 'none';
      }
    });
  }

  void _onUseAddressAsPickupChanged(bool? value) {
    setState(() {
      _useAddressAsPickup = value ?? false;
      if (_useAddressAsPickup) {
        // Set default address and clear location
        if (_hasDefaultAddress) {
          _addressController.text = _defaultAddress!;
          _pickupLocationType = 'address';
        }
        // Clear current location when using address
        if (_currentPosition != null && !_hasDefaultLocation) {
          _currentPosition = null;
        }
      } else {
        // Clear address field when unchecking
        _addressController.clear();

        // Restore default states if available
        if (_hasDefaultLocation) {
          _currentPosition = _defaultLocation;
          _pickupLocationType = 'coordinates';
        } else if (_hasDefaultAddress) {
          _addressController.text = _defaultAddress!;
          _pickupLocationType = 'address';
        } else {
          _pickupLocationType = 'none';
        }
      }
    });
  }

  void _clearCurrentLocation() {
    setState(() {
      _currentPosition = null;

      // Reset to default states
      if (_hasDefaultAddress && !_useAddressAsPickup) {
        _addressController.text = _defaultAddress!;
        _pickupLocationType = 'address';
      } else if (_useAddressAsPickup && _hasDefaultAddress) {
        _addressController.text = _defaultAddress!;
        _pickupLocationType = 'address';
      } else if (_addressController.text.trim().isEmpty && !_useAddressAsPickup) {
        _pickupLocationType = 'none';
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Current location cleared'),
        backgroundColor: Colors.orange,
      ),
    );
  }

  bool _shouldDisableLocationButton() {
    // Disable if using address as pickup or if manually entered address exists
    return _useAddressAsPickup ||
        (_addressController.text.trim().isNotEmpty && !_hasDefaultLocation);
  }

  bool _shouldDisableAddressField() {
    // Disable if using address as pickup or if current location is set (and not default)
    return _useAddressAsPickup ||
        (_currentPosition != null && !_hasDefaultLocation);
  }

  String _getPickupLocationSummary() {
    if (_useAddressAsPickup) {
      return 'Using default address as pickup location';
    } else if (_currentPosition != null) {
      if (_hasDefaultLocation && _currentPosition == _defaultLocation) {
        return 'Using default location coordinates';
      } else {
        return 'Using current location coordinates';
      }
    } else if (_addressController.text.trim().isNotEmpty) {
      if (_hasDefaultAddress && _addressController.text.trim() == _defaultAddress) {
        return 'Using default pickup address';
      } else {
        return 'Using custom address';
      }
    }
    return 'No pickup location set';
  }

  bool _validatePickupLocation() {
    final bool hasAddress = _addressController.text.trim().isNotEmpty || _useAddressAsPickup;
    final bool hasLocation = _currentPosition != null;

    if (!hasAddress && !hasLocation) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please provide either an address or get current location for pickup'),
          backgroundColor: Colors.red,
        ),
      );
      return false;
    }

    // Ensure only one method is being used
    if (hasAddress && hasLocation && !_useAddressAsPickup && !_hasDefaultLocation) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please use only one pickup location method (either address or location)'),
          backgroundColor: Colors.red,
        ),
      );
      return false;
    }

    return true;
  }

  Future<void> _submitForm() async {
    final String? userId = await getUserId();
    if (userId != null) {
      if (_formKey.currentState!.validate() && _validatePickupLocation()) {

        // Collect all product data with proper types
        final List<ProductData> productsData = _products.map((product) => {
          'productName': product.nameController.text.trim(),
          'amount': double.parse(product.amountController.text.trim()),
        }).toList();

        // Prepare pickup location data with proper types
        final PickupLocationData pickupLocationData = {};

        if (_useAddressAsPickup) {
          pickupLocationData['type'] = 'address';
          pickupLocationData['default_pickup_address'] = _defaultAddress ?? '';
          pickupLocationData['isDefault'] = true;
        } else if (_addressController.text.trim().isNotEmpty && _currentPosition == null) {
          pickupLocationData['type'] = 'address';
          pickupLocationData['default_pickup_address'] = _addressController.text.trim();
          pickupLocationData['isDefault'] = _hasDefaultAddress &&
              _addressController.text.trim() == _defaultAddress;
        } else if (_currentPosition != null) {
          pickupLocationData['type'] = 'coordinates';
          pickupLocationData['latitude'] = _currentPosition!.latitude;
          pickupLocationData['longitude'] = _currentPosition!.longitude;
          pickupLocationData['accuracy'] = _currentPosition!.accuracy;
          pickupLocationData['isDefault'] = _hasDefaultLocation &&
              _currentPosition == _defaultLocation;
        }

        try {
          // Store data in firebase with proper types
          await firestore.collection("harvest_notification").doc().set({
            'products': productsData,
            'notes': _notesController.text.trim(),
            'pickup_location': pickupLocationData,
            'farmer_id': userId,
            'created_at': FieldValue.serverTimestamp(),
            'status': 'Pending',
            'isComplete': false,
            'isActive': true,
            'referenceNumber': '',
            'price': 0.00, // Explicit double
          });

          // Show success message
          NotificationService.showLocalNotification(
            title: 'New harvest notification',
            body: 'Your new harvest notification has been sent',
          );

          // Clear the form
          _clearForm();
          Navigator.of(context).push(
            MaterialPageRoute(builder: (context) => InformPage(uid: userId)),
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
      if (position != null) {
        _pickupLocationType = 'coordinates';
        // Clear address if location is obtained (unless it's default)
        if (!_hasDefaultAddress || _addressController.text != _defaultAddress) {
          _addressController.clear();
        }
      }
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
      _useAddressAsPickup = false;
      _pickupLocationType = 'none';
      // Reset products to single empty product
      for (var product in _products) {
        product.dispose();
      }
      _products = [ProductItem()];
    });

    // Restore defaults
    _setDefaultPickupAddress();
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
    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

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
                'New harvest notification',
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
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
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
                        TypeAheadFormField(
                          textFieldConfiguration: TextFieldConfiguration(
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
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            ),
                          ),
                          suggestionsCallback: (pattern) async {
                            final input = pattern.trim().toLowerCase();
                            if (input.isEmpty) return [];

                            final snapshot = await FirebaseFirestore.instance
                                .collection('product_data')
                                .where('name', isGreaterThanOrEqualTo: input)
                                .where('name', isLessThan: input + 'z')
                                .limit(5)
                                .get();

                            return snapshot.docs.map((doc) => doc['name'].toString()).toList();
                          },
                          itemBuilder: (context, suggestion) {
                            return ListTile(
                              title: Text(suggestion),
                            );
                          },
                          onSuggestionSelected: (suggestion) {
                            _products[index].nameController.text = suggestion;
                          },
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter product name';
                            }
                            if (value.trim().length < 2) {
                              return 'Product name must be at least 2 characters';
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
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter amount';
                            }
                            final double? number = double.tryParse(value.trim());
                            if (number == null || number <= 0) {
                              return 'Please enter valid amount greater than 0';
                            }
                            if (number > 10000) {
                              return 'Amount cannot exceed 10,000 kg';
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
              const SizedBox(height: 8),
              Text(
                'Current: ${_getPickupLocationSummary()}',
                style: TextStyle(
                  fontSize: 12,
                  color: _pickupLocationType == 'none' ? Colors.red : Colors.green,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 16),

              // Checkbox for using default address as pickup
              if (_hasDefaultAddress)
                Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.blue.shade200),
                  ),
                  child: CheckboxListTile(
                    title: const Text(
                      'Set Address as pickup address',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    subtitle: Text(
                      _defaultAddress ?? '',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    value: _useAddressAsPickup,
                    onChanged: _onUseAddressAsPickupChanged,
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                  ),
                ),

              // Address Input
              const Text(
                'Pickup Address',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _addressController,
                maxLines: 2,
                enabled: !_shouldDisableAddressField(),
                onChanged: _onAddressChanged,
                decoration: InputDecoration(
                  hintText: _useAddressAsPickup
                      ? 'Using default pickup address'
                      : _currentPosition != null
                      ? 'Location coordinates are being used'
                      : 'Enter pickup location address',
                  hintStyle: TextStyle(
                    color: _shouldDisableAddressField() ? Colors.grey.shade400 : Colors.grey,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(
                      color: _shouldDisableAddressField() ? Colors.grey.shade300 : Colors.grey,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: Colors.green),
                  ),
                  disabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  filled: _shouldDisableAddressField(),
                  fillColor: _shouldDisableAddressField() ? Colors.grey.shade100 : null,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // const Center(
              //   child: Text(
              //     '-- OR --',
              //     style: TextStyle(
              //       fontSize: 16,
              //       fontWeight: FontWeight.w500,
              //       color: Colors.grey,
              //     ),
              //   ),
              // ),
              // const SizedBox(height: 16),

              // Current Location Section
              // const Text(
              //   'Current Location',
              //   style: TextStyle(
              //     fontSize: 16,
              //     fontWeight: FontWeight.w500,
              //     color: Colors.black,
              //   ),
              // ),
              // const SizedBox(height: 8),
              //
              // Row(
              //   children: [
              //     Expanded(
              //       child: LocationButton(
              //         onLocationObtained: _handleLocationObtained,
              //         isButtonDisabled: _shouldDisableLocationButton(),
              //       ),
              //     ),
              //     if (_currentPosition != null)
              //       Container(
              //         margin: const EdgeInsets.only(left: 8),
              //         child: IconButton(
              //           onPressed: _clearCurrentLocation,
              //           icon: const Icon(Icons.clear, color: Colors.red),
              //           tooltip: 'Clear location',
              //           style: IconButton.styleFrom(
              //             backgroundColor: Colors.red.shade50,
              //             foregroundColor: Colors.red,
              //           ),
              //         ),
              //       ),
              //   ],
              // ),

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
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _hasDefaultLocation && _currentPosition == _defaultLocation
                                  ? 'Default location coordinates:'
                                  : 'Current location coordinates:',
                              style: TextStyle(
                                color: Colors.green.shade700,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Text(
                              'Lat: ${_currentPosition!.latitude.toStringAsFixed(6)}, '
                                  'Lng: ${_currentPosition!.longitude.toStringAsFixed(6)}',
                              style: TextStyle(
                                color: Colors.green.shade700,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

              // Warning for disabled location button
              // if (_shouldDisableLocationButton())
              //   Container(
              //     margin: const EdgeInsets.only(top: 8),
              //     padding: const EdgeInsets.all(12),
              //     decoration: BoxDecoration(
              //       color: Colors.orange.shade50,
              //       borderRadius: BorderRadius.circular(8),
              //       border: Border.all(color: Colors.orange.shade200),
              //     ),
              //     child: Row(
              //       children: [
              //         Icon(Icons.info, color: Colors.orange.shade600, size: 20),
              //         const SizedBox(width: 8),
              //         Expanded(
              //           child: Text(
              //             'Location button is disabled because an address is already set. Clear the address to use location.',
              //             style: TextStyle(
              //               color: Colors.orange.shade700,
              //               fontSize: 12,
              //             ),
              //           ),
              //         ),
              //       ],
              //     ),
              //   ),

              //const SizedBox(height: 24),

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
                maxLength: 500,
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
                    backgroundColor: Colors.green,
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
