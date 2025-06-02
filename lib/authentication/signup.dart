import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/gestures.dart';
import '../component/getlocation.dart';
import '../firebase/google.dart';
import '../home/home.dart';
import '../notification_service.dart';
import '../privacy_policy/policy.dart';
import '../term_condition/condition.dart';
import '../util/util.dart';
import 'login.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Form controllers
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
  final _defaultPickupAddressController = TextEditingController();

  // State variables
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  Position? _currentPosition;
  DateTime _selectedDate = DateTime.now();
  bool _isLoading = false;
  bool _isGoogleLoading = false;
  bool _agreedToTerms = false;
  bool _setAddressAsDefault = false;
  bool _isLocationButtonUsed = false; // New state to track if location button was used

  @override
  void initState() {
    super.initState();
    // Add listener to update default pickup address when main address changes
    _addressController.addListener(_updateDefaultPickupAddress);
    // Add listener to detect typing in default pickup address
    _defaultPickupAddressController.addListener(_handleDefaultPickupTyping);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _conpasswordController.dispose();
    _dobController.dispose();
    _nicController.dispose();
    _addressController.removeListener(_updateDefaultPickupAddress);
    _addressController.dispose();
    _provinceController.dispose();
    _districtController.dispose();
    _contactnumberController.dispose();
    _defaultPickupAddressController.removeListener(_handleDefaultPickupTyping);
    _defaultPickupAddressController.dispose();
    super.dispose();
  }

  void _updateDefaultPickupAddress() {
    if (_setAddressAsDefault) {
      _defaultPickupAddressController.text = _addressController.text;
    }
  }

  void _handleDefaultPickupTyping() {
    // Update state when user types in default pickup address
    setState(() {
      // No need to change _isLocationButtonUsed here
    });
  }

  Future<bool> _checkNicExists(String nic) async {
    try {
      final result = await _firestore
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
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().subtract(const Duration(days: 365 * 18)),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
      builder: (context, child) => Theme(
        data: ThemeData.light().copyWith(
          primaryColor: const Color(0xFF5C8D69),
          colorScheme: const ColorScheme.light(primary: Color(0xFF5C8D69)),
          buttonTheme: const ButtonThemeData(textTheme: ButtonTextTheme.primary),
        ),
        child: child!,
      ),
    );

    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _dobController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  void _handleLocationObtained(Position? position) {
    setState(() {
      _currentPosition = position;
      _isLocationButtonUsed = position != null; // Set flag when location is obtained
      if (_isLocationButtonUsed) {
        _defaultPickupAddressController.clear(); // Clear text field when location is used
      }
    });
  }

  Future<void> _registerUser() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final nicExists = await _checkNicExists(_nicController.text);
      if (nicExists) {
        _showSnackBar('NIC already registered', Colors.red);
        return;
      }

      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      final userData = {
        "uid": userCredential.user!.uid, // String
        "name": _nameController.text.trim(), // String
        "email": _emailController.text.trim().toLowerCase(), // String
        "dob": _dobController.text.trim(), // String
        "nic": _nicController.text.trim(), // String
        "contact_number": _contactnumberController.text.trim(), // String
        "address": _addressController.text.trim(), // String
        "province": _provinceController.text.trim(), // String
        "district": _districtController.text.trim(), // String
        "pickup_location": _currentPosition != null
            ? {
          "latitude": _currentPosition!.latitude, // double
          "longitude": _currentPosition!.longitude, // double
        }
            : null, // Map<String, double> or null
        "auth_provider": "email", // String
        "created_at": FieldValue.serverTimestamp(), // Timestamp
        "updated_at": FieldValue.serverTimestamp(), // Timestamp
        "is_active": true, // Boolean
        if (_setAddressAsDefault && _defaultPickupAddressController.text.isNotEmpty)
          "default_pickup_address": _defaultPickupAddressController.text.trim(), // String
      };

      await _firestore.collection("user_data").doc(userCredential.user!.uid).set(userData);

      _showSnackBar('Registration successful!', const Color(0xFF5C8D69));
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
      _clearForm();
    } on FirebaseAuthException catch (e) {
      String errorMessage = 'Registration failed. Please try again.';
      if (e.code == 'weak-password') {
        errorMessage = 'Password is too weak.';
      } else if (e.code == 'email-already-in-use') {
        errorMessage = 'Email is already registered.';
      }
      _showSnackBar(errorMessage, Colors.red);
    } catch (e) {
      _showSnackBar('Error: $e', Colors.red);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _signUpWithGoogle() async {
    setState(() => _isGoogleLoading = true);

    try {
      final result = await AuthService().signUpWithGoogle();

      if (result == null) {
        _showSnackBar('Google sign-up was cancelled', Colors.orange);
        return;
      }

      final userCredential = result['userCredential'] as UserCredential;
      final isNewUser = result['isNewUser'] as bool;

      if (!isNewUser) {
        await saveUserId(userCredential.user!.uid);
        _showSnackBar('Welcome back! Logged in successfully.', const Color(0xFF5C8D69));
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const HomePage()),
              (Route<dynamic> route) => false,
        );
        NotificationService.showLocalNotification(
          title: 'Hello, Welcome!',
          body: 'Goviya Modern solution to help farmers!',
        );
      } else {
        final googleUser = result['googleUser'] as GoogleSignInAccount;
        _showAdditionalInfoDialog(userCredential, googleUser);
      }
    } catch (e) {
      _showSnackBar('Google sign-up failed: $e', Colors.red);
    } finally {
      setState(() => _isGoogleLoading = false);
    }
  }

  void _showAdditionalInfoDialog(UserCredential userCredential, GoogleSignInAccount googleUser) {
    final dobController = TextEditingController();
    final nicController = TextEditingController();
    final contactController = TextEditingController();
    final addressController = TextEditingController();
    final provinceController = TextEditingController();
    final districtController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    bool isDialogLoading = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Complete Your Profile'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Welcome ${googleUser.displayName}!\nPlease provide additional information:'),
                  const SizedBox(height: 8),
                  _buildTermsAndPolicyText(context),
                  const SizedBox(height: 16),
                  _buildTextFormField(
                    controller: dobController,
                    label: 'Date of Birth',
                    readOnly: true,
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.calendar_today),
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now().subtract(const Duration(days: 365 * 18)),
                          firstDate: DateTime(1950),
                          lastDate: DateTime.now(),
                        );
                        if (picked != null) {
                          dobController.text = DateFormat('yyyy-MM-dd').format(picked);
                        }
                      },
                    ),
                    validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  _buildTextFormField(
                    controller: nicController,
                    label: 'NIC',
                    validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  _buildTextFormField(
                    controller: contactController,
                    label: 'Contact Number',
                    keyboardType: TextInputType.phone,
                    validator: (value) {
                      if (value?.isEmpty ?? true) return 'Required';
                      if (!RegExp(r'^\d{10}$').hasMatch(value!)) return 'Invalid number';
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  _buildTextFormField(
                    controller: addressController,
                    label: 'Address',
                    validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  _buildTextFormField(
                    controller: provinceController,
                    label: 'Province',
                    validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  _buildTextFormField(
                    controller: districtController,
                    label: 'District',
                    validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            ElevatedButton(
              onPressed: isDialogLoading
                  ? null
                  : () async {
                if (!formKey.currentState!.validate()) return;

                setDialogState(() => isDialogLoading = true);

                try {
                  final nicExists = await _checkNicExists(nicController.text);
                  if (nicExists) {
                    _showSnackBar('NIC already registered', Colors.red);
                    return;
                  }

                  final success = await AuthService().saveGoogleUserData(
                    userCredential: userCredential,
                    googleUser: googleUser,
                    dob: dobController.text.trim(), // String
                    nic: nicController.text.trim(), // String
                    contactNumber: contactController.text.trim(), // String
                    address: addressController.text.trim(), // String
                    province: provinceController.text.trim(), // String
                    district: districtController.text.trim(), // String
                    location: _currentPosition != null
                        ? {
                      "latitude": _currentPosition!.latitude, // double
                      "longitude": _currentPosition!.longitude, // double
                    }
                        : null, // Map<String, double> or null
                  );

                  if (success) {
                    await saveUserId(userCredential.user!.uid);
                    Navigator.of(context).pop();
                    _showSnackBar('Registration successful!', const Color(0xFF5C8D69));
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (_) => const HomePage()),
                          (Route<dynamic> route) => false,
                    );
                    NotificationService.showLocalNotification(
                      title: 'Hello, Welcome !',
                      body: 'Goviya Modern solution to help farmers!',
                    );
                  } else {
                    throw Exception('Failed to save user data');
                  }
                } catch (e) {
                  _showSnackBar('Error: $e', Colors.red);
                } finally {
                  setDialogState(() => isDialogLoading = false);
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF5C8D69)),
              child: isDialogLoading
                  ? const SizedBox(
                height: 16,
                width: 16,
                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
              )
                  : const Text('Complete Registration', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  void _showSnackBar(String message, Color backgroundColor) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: backgroundColor),
    );
  }

  void _clearForm() {
    _formKey.currentState?.reset();
    _nameController.clear();
    _emailController.clear();
    _passwordController.clear();
    _conpasswordController.clear();
    _dobController.clear();
    _nicController.clear();
    _addressController.clear();
    _provinceController.clear();
    _districtController.clear();
    _contactnumberController.clear();
    _defaultPickupAddressController.clear();
    setState(() {
      _currentPosition = null;
      _selectedDate = DateTime.now();
      _agreedToTerms = false;
      _setAddressAsDefault = false;
      _isLocationButtonUsed = false;
    });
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

  Widget _buildTextFormField({
    required TextEditingController controller,
    required String label,
    TextInputType? keyboardType,
    bool readOnly = false,
    Widget? suffixIcon,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      decoration: _inputDecoration(label, suffixIcon: suffixIcon),
      keyboardType: keyboardType,
      readOnly: readOnly,
      validator: validator,
    );
  }

  Widget _buildTermsAndPolicyText(BuildContext context) {
    return RichText(
      text: TextSpan(
        text: 'By completing registration, you agree to our ',
        style: const TextStyle(color: Colors.black, fontSize: 12),
        children: [
          TextSpan(
            text: 'terms and conditions',
            style: const TextStyle(color: Colors.blue, decoration: TextDecoration.underline),
            recognizer: TapGestureRecognizer()
              ..onTap = () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const TermsAndConditionsScreen()),
              ),
          ),
          const TextSpan(text: ' and '),
          TextSpan(
            text: 'privacy policy',
            style: const TextStyle(color: Colors.blue, decoration: TextDecoration.underline),
            recognizer: TapGestureRecognizer()
              ..onTap = () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PrivacyPolicyScreen()),
              ),
          ),
          const TextSpan(text: '.'),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Determine if default pickup address is being manually edited
    final isDefaultPickupManuallyEdited = _defaultPickupAddressController.text.isNotEmpty && !_setAddressAsDefault;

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
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Hello! Register to get\nstarted',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black),
                ),
                const SizedBox(height: 32),
                _buildTextFormField(
                  controller: _nameController,
                  label: 'Name',
                  validator: (value) {
                    if (value == null || value.isEmpty) return 'Enter your name';
                    if (value.trim().length < 2) return 'At least 2 characters';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                _buildTextFormField(
                  controller: _emailController,
                  label: 'Email',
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
                GestureDetector(
                  onTap: () => _selectDate(context),
                  child: AbsorbPointer(
                    child: _buildTextFormField(
                      controller: _dobController,
                      label: 'Date of Birth',
                      suffixIcon: const Icon(Icons.calendar_today),
                      validator: (value) => value?.isEmpty ?? true ? 'Select date of birth' : null,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                _buildTextFormField(
                  controller: _nicController,
                  label: 'NIC',
                  validator: (value) => value?.isEmpty ?? true ? 'Enter NIC' : null,
                ),
                const SizedBox(height: 16),
                _buildTextFormField(
                  controller: _contactnumberController,
                  label: 'Contact Number',
                  keyboardType: TextInputType.phone,
                  validator: (value) {
                    if (value == null || value.isEmpty) return 'Enter contact number';
                    if (!RegExp(r'^\d{10}$').hasMatch(value)) return 'Invalid number';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                _buildTextFormField(
                  controller: _addressController,
                  label: 'Address',
                  validator: (value) => value?.isEmpty ?? true ? 'Enter address' : null,
                ),
                const SizedBox(height: 16),
                _buildTextFormField(
                  controller: _provinceController,
                  label: 'Province',
                  validator: (value) => value?.isEmpty ?? true ? 'Enter province' : null,
                ),
                const SizedBox(height: 16),
                _buildTextFormField(
                  controller: _districtController,
                  label: 'District',
                  validator: (value) => value?.isEmpty ?? true ? 'Enter district' : null,
                ),
                const SizedBox(height: 24),
                _buildTextFormField(
                  controller: _passwordController,
                  label: 'Password',
                  suffixIcon: IconButton(
                    icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility),
                    onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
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
                _buildTextFormField(
                  controller: _conpasswordController,
                  label: 'Confirm Password',
                  suffixIcon: IconButton(
                    icon: Icon(_obscureConfirmPassword ? Icons.visibility_off : Icons.visibility),
                    onPressed: () => setState(() => _obscureConfirmPassword = !_obscureConfirmPassword),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) return 'Confirm password';
                    if (value != _passwordController.text) return 'Passwords mismatch';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                _buildTextFormField(
                  controller: _defaultPickupAddressController,
                  label: 'Default Pickup Address (Optional)',
                  readOnly: _setAddressAsDefault || _isLocationButtonUsed,
                ),
                const SizedBox(height: 8),
                // Row(
                //   children: [
                //     Checkbox(
                //       value: _setAddressAsDefault,
                //       onChanged: (value) {
                //         setState(() {
                //           _setAddressAsDefault = value ?? false;
                //           if (_setAddressAsDefault) {
                //             _defaultPickupAddressController.text = _addressController.text;
                //             _isLocationButtonUsed = false; // Reset location button usage
                //             _currentPosition = null; // Clear current position
                //           } else {
                //             _defaultPickupAddressController.clear();
                //           }
                //         });
                //       },
                //     ),
                //     const Text('Set address as default pickup location'),
                //   ],
                // ),
                // const Center(child: Text('-- OR --', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Colors.grey))),
                // const SizedBox(height: 10),
                // const Text('Set Current location as default pickup location'),
                // const SizedBox(height: 10),
                // LocationButton(
                //   onLocationObtained: _handleLocationObtained,
                //   enabled: !_setAddressAsDefault && !isDefaultPickupManuallyEdited,
                // ),
                const SizedBox(height: 24),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Checkbox(
                      value: _agreedToTerms,
                      onChanged: (value) => setState(() => _agreedToTerms = value ?? false),
                    ),
                    Expanded(child: _buildTermsAndPolicyText(context)),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _isLoading || !_agreedToTerms ? null : _registerUser,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF5C8D69),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: _isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text('Register', style: TextStyle(color: Colors.white)),
                  ),
                ),
                const SizedBox(height: 24),
                const Center(child: Text('-- Or --', style: TextStyle(color: Colors.black54, fontSize: 14))),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton(
                      onPressed: _isGoogleLoading || !_agreedToTerms ? null : _signUpWithGoogle,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                          side: BorderSide(color: Colors.grey.shade300),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      ),
                      child: _isGoogleLoading
                          ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(color: Color(0xFF5C8D69), strokeWidth: 2),
                      )
                          : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Image.asset('assets/images/google_logo.png', height: 24),
                          const SizedBox(width: 10),
                          const Text("SignUp with Google", style: TextStyle(color: Colors.black)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text("Have an account? ", style: TextStyle(color: Colors.black54, fontSize: 14)),
                    GestureDetector(
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginScreen())),
                      child: const Text(
                        "Login Now",
                        style: TextStyle(color: Color(0xFF5C8D69), fontSize: 14, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PrivacyPolicyScreen())),
                        style: TextButton.styleFrom(foregroundColor: Colors.grey.withOpacity(0.8)),
                        child: const Text('Privacy Policy', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w400)),
                      ),
                      TextButton(
                        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TermsAndConditionsScreen())),
                        style: TextButton.styleFrom(foregroundColor: Colors.grey.withOpacity(0.8)),
                        child: const Text('Terms & Conditions', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w400)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}