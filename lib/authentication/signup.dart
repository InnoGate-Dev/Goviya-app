import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../component/getlocation.dart';
import 'login.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({Key? key}) : super(key: key);

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _conpasswordController = TextEditingController();
  final _dobController = TextEditingController();
  final _nicController = TextEditingController();
  final _addressController = TextEditingController();
  final _provinceController = TextEditingController();
  final _districtController = TextEditingController();
  final _contactnumberController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  Position? _currentPosition;
  DateTime _selectedDate = DateTime.now();
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _conpasswordController.dispose();
    _dobController.dispose();
    _nicController.dispose();
    _addressController.dispose();
    _provinceController.dispose();
    _districtController.dispose();
    _contactnumberController.dispose();
    super.dispose();
  }

  Future<bool> _checkNicExists(String nic) async {
    try {
      final QuerySnapshot result = await firestore
          .collection("user_data")
          .where("nic", isEqualTo: nic.trim())
          .limit(1)
          .get();
      return result.docs.isNotEmpty;
    } catch (e) {
      print('Error checking NIC: $e');
      return false;
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().subtract(const Duration(days: 365 * 18)),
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

    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _dobController.text = DateFormat('yyyy-MM-dd').format(_selectedDate);
      });
    }
  }

  void _handleLocationObtained(Position? position) {
    setState(() {
      _currentPosition = position;
    });
  }

  Future<void> _registerUser() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      // Check NIC uniqueness
      bool nicExists = await _checkNicExists(_nicController.text);
      if (nicExists) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('NIC already registered')));
        return;
      }

      // Create user in Firebase Authentication
      UserCredential userCredential =
      await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _emailController.text,
        password: _passwordController.text,
      );

      // Save additional user data to Firestore
      await firestore.collection("user_data").doc(userCredential.user!.uid).set({
        "uid": userCredential.user!.uid,
        "name": _nameController.text.trim(),
        "email": _emailController.text.trim().toLowerCase(),
        "dob": _dobController.text.trim(),
        "nic": _nicController.text.trim(),
        "contact_number": _contactnumberController.text.trim(),
        "address": _addressController.text.trim(),
        "province": _provinceController.text.trim(),
        "district": _districtController.text.trim(),
        "location": _currentPosition != null
            ? {
          "latitude": _currentPosition!.latitude,
          "longitude": _currentPosition!.longitude,
        }
            : null,
        "created_at": FieldValue.serverTimestamp(),
        "updated_at": FieldValue.serverTimestamp(),
        "is_active": true,
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Registration successful!'),
          backgroundColor: Color(0xFF5C8D69),
        ),
      );

      Navigator.of(context).push(
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );

      _clearForm();

    } on FirebaseAuthException catch (e) {
      String errorMessage = 'Registration failed. Please try again.';
      if (e.code == 'weak-password') {
        errorMessage = 'Password is too weak.';
      } else if (e.code == 'email-already-in-use') {
        errorMessage = 'Email is already registered.';
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(errorMessage), backgroundColor: Colors.red),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _clearForm() {
    _formKey.currentState?.reset();
    _currentPosition = null;
    _selectedDate = DateTime.now();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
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
                  const Text(
                    'Hello! Register to get',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const Text(
                    'started',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Name Field
                  TextFormField(
                    controller: _nameController,
                    decoration: _inputDecoration('Name'),
                    validator: (value) {
                      if (value == null || value.isEmpty) return 'Enter your name';
                      if (value.trim().length < 2) return 'At least 2 characters';
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Email Field
                  TextFormField(
                    controller: _emailController,
                    decoration: _inputDecoration('Email'),
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) {
                      if (value == null || value.isEmpty) return 'Enter your email';
                      if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                        return 'Enter valid email';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Date of Birth Field
                  GestureDetector(
                    onTap: () => _selectDate(context),
                    child: AbsorbPointer(
                      child: TextFormField(
                        controller: _dobController,
                        decoration: _inputDecoration('Date of Birth',
                            suffixIcon: const Icon(Icons.calendar_today)),
                        validator: (value) =>
                        value?.isEmpty ?? true ? 'Select date of birth' : null,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // NIC Field
                  TextFormField(
                    controller: _nicController,
                    decoration: _inputDecoration('NIC'),
                    validator: (value) =>
                    value?.isEmpty ?? true ? 'Enter NIC' : null,
                  ),
                  const SizedBox(height: 16),

                  // Contact Number Field
                  TextFormField(
                    controller: _contactnumberController,
                    decoration: _inputDecoration('Contact Number'),
                    keyboardType: TextInputType.phone,
                    validator: (value) {
                      if (value == null || value.isEmpty) return 'Enter contact number';
                      if (!RegExp(r'^\d{10}$').hasMatch(value)) return 'Invalid number';
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Address Field
                  TextFormField(
                    controller: _addressController,
                    decoration: _inputDecoration('Address'),
                    validator: (value) =>
                    value?.isEmpty ?? true ? 'Enter address' : null,
                  ),
                  const SizedBox(height: 16),

                  // Province Field
                  TextFormField(
                    controller: _provinceController,
                    decoration: _inputDecoration('Province'),
                    validator: (value) =>
                    value?.isEmpty ?? true ? 'Enter province' : null,
                  ),
                  const SizedBox(height: 16),

                  // District Field
                  TextFormField(
                    controller: _districtController,
                    decoration: _inputDecoration('District'),
                    validator: (value) =>
                    value?.isEmpty ?? true ? 'Enter district' : null,
                  ),
                  const SizedBox(height: 24),

                  // Password Field
                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    decoration: _inputDecoration('Password',
                      suffixIcon: IconButton(
                        icon: Icon(_obscurePassword
                            ? Icons.visibility_off
                            : Icons.visibility),
                        onPressed: () => setState(() =>
                        _obscurePassword = !_obscurePassword),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) return 'Enter password';
                      if (value.length < 8) return 'At least 8 characters';
                      if (!RegExp(r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)').hasMatch(value)) {
                        return 'Requires uppercase, lowercase, number';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Confirm Password Field
                  TextFormField(
                    controller: _conpasswordController,
                    obscureText: _obscureConfirmPassword,
                    decoration: _inputDecoration('Confirm Password',
                      suffixIcon: IconButton(
                        icon: Icon(_obscureConfirmPassword
                            ? Icons.visibility_off
                            : Icons.visibility),
                        onPressed: () => setState(() =>
                        _obscureConfirmPassword = !_obscureConfirmPassword),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) return 'Confirm password';
                      if (value != _passwordController.text) return 'Passwords mismatch';
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Location Section
                  const Text('Set Default location (Optional)',
                      style: TextStyle(color: Colors.black45)),
                  const SizedBox(height: 5),
                  LocationButton(onLocationObtained: _handleLocationObtained),
                  const SizedBox(height: 24),

                  // Register Button
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _registerUser,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF5C8D69),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8)),
                      ),
                      child: _isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text('Register',
                          style: TextStyle(color: Colors.white)),
                    ),
                  ),
                  // ... Rest of your UI elements (Social login, login link)
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint, {Widget? suffixIcon}) {
    return InputDecoration(
      hintText: hint,
      fillColor: Colors.grey[200],
      filled: true,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide.none,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      suffixIcon: suffixIcon,
    );
  }
}