import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
// import 'package:geolocator/geolocator.dart';
// import 'package:permission_handler/permission_handler.dart';

import '../firebase/firestore_service.dart';
import '../models/user.dart';
import '../notification_service.dart';

class AccountSettingsScreen extends StatefulWidget {
  final String uid;
  AccountSettingsScreen({required this.uid});

  @override
  State<AccountSettingsScreen> createState() => _AccountSettingsScreen();
}

class _AccountSettingsScreen extends State<AccountSettingsScreen> {
  // Form controllers
  final _formKey = GlobalKey<FormState>();
  final _firestoreService = FirestoreService();

  // Text editing controllers
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _nicController;
  late TextEditingController _addressController;
  late TextEditingController _contactnumberController;
  late TextEditingController _districtController;
  late TextEditingController _provinceController;
  late TextEditingController _dobController;
  late TextEditingController _passwordController;
  late TextEditingController _conpasswordController;

  bool isLoading = true;
  //bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    initializeControllers();
    loadUserData();
  }

  void initializeControllers() {
    _nameController = TextEditingController();
    _emailController = TextEditingController();
    _nicController = TextEditingController();
    _addressController = TextEditingController();
    _contactnumberController = TextEditingController();
    _districtController = TextEditingController();
    _provinceController = TextEditingController();
    _dobController = TextEditingController();
    _passwordController = TextEditingController();
    _conpasswordController = TextEditingController();
  }

  void loadUserData() async {
    try {
      UserModel? user = await _firestoreService.getUser(widget.uid);
      if (user != null) {
        _nameController.text = user.name ?? '';
        _emailController.text = user.email ?? '';
        _nicController.text = user.nic ?? '';
        _addressController.text = user.address ?? '';
        _contactnumberController.text = user.contactNumber ?? '';
        _districtController.text = user.district ?? '';
        _provinceController.text = user.province ?? '';
        _dobController.text = user.dob ?? '';
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading user data: $e')),
      );
    } finally {
      setState(() => isLoading = false);
    }
  }

  void _submitForm() async {
    if (_formKey.currentState!.validate()) {
      try {
        // First get the current user data to preserve existing fields
        UserModel currentUser = await _firestoreService.getUser(widget.uid) ??
            UserModel(
              uid: widget.uid,
              name: '',
              email: '',
              nic: '',
              address: '',
              contactNumber: '',
              district: '',
              province: '',
              dob: '',
              createdAt: DateTime.now(),
              updatedAt: DateTime.now(),
            );

        // Create updated user with preserved fields
        UserModel updatedUser = UserModel(
          uid: widget.uid,
          name: _nameController.text.trim(),
          email: _emailController.text.trim().toLowerCase(),
          nic: _nicController.text.trim(),
          address: _addressController.text.trim(),
          contactNumber: _contactnumberController.text.trim(),
          district: _districtController.text.trim(),
          province: _provinceController.text.trim(),
          dob: _dobController.text.trim(),
          pickupLocation: currentUser.pickupLocation,
          authProvider: currentUser.authProvider,
          createdAt: currentUser.createdAt,
          updatedAt: DateTime.now(), // Update the timestamp
          isActive: currentUser.isActive,
          defaultPickupAddress: currentUser.defaultPickupAddress,
        );

        await _firestoreService.updateUser(widget.uid, updatedUser);

        NotificationService.showLocalNotification(
          title: 'Profile details Update',
          body: 'Your Profile details has been Updated successfully',
        );
        Navigator.pop(context);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error updating user data: $e')),
        );
      }
    }
  }
  // Handle date picking
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().subtract(const Duration(days: 365 * 18)), // 18 years ago
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            primaryColor: const Color(0xFF5C8D69),
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF5C8D69),
            ),
            buttonTheme: const ButtonThemeData(
              textTheme: ButtonTextTheme.primary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _dobController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  @override
  void dispose() {
    // Dispose all controllers to prevent memory leaks
    _nameController.dispose();
    _emailController.dispose();
    _nicController.dispose();
    _addressController.dispose();
    _contactnumberController.dispose();
    _districtController.dispose();
    _provinceController.dispose();
    _dobController.dispose();
    _passwordController.dispose();
    _conpasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: const Text(
            'Account Settings',
            style: TextStyle(
              color: Colors.black,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        body: const Center(
          child: CircularProgressIndicator(
            color: Color(0xFF5C8D69),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'Account Settings',
          style: TextStyle(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),

                  // Form Fields
                  _buildTextField(
                    controller: _nameController,
                    hintText: 'Name',
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your name';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  _buildTextField(
                    controller: _emailController,
                    hintText: 'Email',
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your email';
                      }
                      if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                        return 'Please enter a valid email';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Date of Birth field
                  GestureDetector(
                    onTap: () => _selectDate(context),
                    child: AbsorbPointer(
                      child: _buildTextField(
                        controller: _dobController,
                        hintText: 'Date of Birth',
                        suffixIcon: const Icon(Icons.calendar_today, size: 20),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please select your date of birth';
                          }
                          return null;
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  _buildTextField(
                    controller: _nicController,
                    hintText: 'NIC',
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your NIC';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  _buildTextField(
                    controller: _contactnumberController,
                    hintText: 'Contact Number',
                    keyboardType: TextInputType.phone,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your contact number';
                      } else if (!RegExp(r'^\d{10}$').hasMatch(value)) {
                        return 'Enter a valid 10-digit contact number';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  _buildTextField(
                    controller: _addressController,
                    hintText: 'Address',
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your address';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  _buildTextField(
                    controller: _provinceController,
                    hintText: 'Province',
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your province';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  _buildTextField(
                    controller: _districtController,
                    hintText: 'District',
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your district';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),
                  // Update Button
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _submitForm,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF5C8D69),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'Update Details',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Helper method to create consistent text fields
  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
    Widget? suffixIcon,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        hintText: hintText,
        fillColor: Colors.grey[200],
        filled: true,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        suffixIcon: suffixIcon,
      ),
      validator: validator,
    );
  }
}