import 'package:flutter/material.dart';
import '../constants/colors.dart';
import '../constants/custom_button.dart';
import '../constants/custom_input_field.dart';
import '../constants/text_styles.dart';
// import '../widgets/custom_button.dart';
// import '../widgets/custom_input_field.dart';

class CreateNewPasswordScreen extends StatefulWidget {
  const CreateNewPasswordScreen({Key? key}) : super(key: key);

  @override
  State<CreateNewPasswordScreen> createState() => _CreateNewPasswordScreenState();
}

class _CreateNewPasswordScreenState extends State<CreateNewPasswordScreen> {
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  bool _isLoading = false;
  String? _passwordError;
  String? _confirmPasswordError;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  bool _isValidPassword(String password) {
    // At least 8 characters, contains letters and numbers
    return password.length >= 8 &&
        RegExp(r'^(?=.*[A-Za-z])(?=.*\d)').hasMatch(password);
  }

  void _resetPassword() async {
    setState(() {
      _passwordError = null;
      _confirmPasswordError = null;
    });

    bool hasError = false;

    if (_passwordController.text.isEmpty) {
      setState(() {
        _passwordError = 'Please enter a password';
      });
      hasError = true;
    } else if (!_isValidPassword(_passwordController.text)) {
      setState(() {
        _passwordError = 'Password must be at least 8 characters with letters and numbers';
      });
      hasError = true;
    }

    if (_confirmPasswordController.text.isEmpty) {
      setState(() {
        _confirmPasswordError = 'Please confirm your password';
      });
      hasError = true;
    } else if (_passwordController.text != _confirmPasswordController.text) {
      setState(() {
        _confirmPasswordError = 'Passwords do not match';
      });
      hasError = true;
    }

    if (hasError) return;

    setState(() {
      _isLoading = true;
    });

    // Simulate API call
    await Future.delayed(const Duration(seconds: 2));

    setState(() {
      _isLoading = false;
    });

    if (mounted) {
      // Show success dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: const Icon(
              Icons.check_circle,
              color: AppColors.primaryGreen,
              size: 64,
            ),
            content: const Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Password Reset Successful',
                  style: AppTextStyles.heading,
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 8),
                Text(
                  'Your password has been reset successfully',
                  style: AppTextStyles.subheading,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
            actions: [
              SizedBox(
                width: double.infinity,
                child: CustomButton(
                  text: 'Login Now',
                  onPressed: () {
                    // Navigate back to login screen
                    Navigator.of(context).popUntil((route) => route.isFirst);
                  },
                ),
              ),
            ],
          );
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ForgetPassColor.backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios,
            color: ForgetPassColor.textPrimary,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              const Text(
                'Create new password',
                style: AppTextStyles.heading,
              ),
              const SizedBox(height: 12),
              const Text(
                'Your new password must be unique from those previously used.',
                style: AppTextStyles.subheading,
              ),
              const SizedBox(height: 20),
              CustomInputField(
                hintText: 'New Password',
                controller: _passwordController,
                obscureText: true,
                errorText: _passwordError,
                onChanged: (value) {
                  if (_passwordError != null) {
                    setState(() {
                      _passwordError = null;
                    });
                  }
                },
              ),
              const SizedBox(height: 20),
              CustomInputField(
                hintText: 'Confirm Password',
                controller: _confirmPasswordController,
                obscureText: true,
                errorText: _confirmPasswordError,
                onChanged: (value) {
                  if (_confirmPasswordError != null) {
                    setState(() {
                      _confirmPasswordError = null;
                    });
                  }
                },
              ),
              const SizedBox(height: 20),
              CustomButton(
                text: 'Reset Password',
                onPressed: _resetPassword,
                isLoading: _isLoading,
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}