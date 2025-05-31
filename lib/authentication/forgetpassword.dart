import 'package:flutter/material.dart';
import '../constants/colors.dart';
import '../constants/custom_button.dart';
import '../constants/custom_input_field.dart';
import '../constants/text_styles.dart';
import '../firebase/forgetpass.dart';
import '../notification_service.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({Key? key}) : super(key: key);

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final TextEditingController _emailController = TextEditingController();
  final AuthService _authService = AuthService();
  bool _isLoading = false;
  String? _errorText;
  bool _linkSent = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  void _sendResetLink() async {
    setState(() {
      _errorText = null;
    });

    if (_emailController.text.isEmpty) {
      setState(() {
        _errorText = 'Please enter your email address';
      });
      return;
    }

    if (!_isValidEmail(_emailController.text)) {
      setState(() {
        _errorText = 'Please enter a valid email address';
      });
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Use Firebase Auth's built-in password reset instead of custom implementation
      // This is more reliable and doesn't require additional setup
      await _authService.sendFirebasePasswordResetEmail(_emailController.text);

      setState(() {
        _isLoading = false;
        _linkSent = true;
      });

      if (mounted) {
        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Password reset email sent successfully'),
            backgroundColor: AppColors.primaryGreen,
            duration: Duration(seconds: 4),
          ),
        );
        NotificationService.showLocalNotification(
          title: 'Password Reset Link',
          body: 'We sent the Password reset link to your email.',
        );
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorText = e.toString().replaceAll('Exception: ', '');
      });
    }
  }

  void _resendLink() async {
    setState(() {
      _linkSent = false;
      _errorText = null;
    });
    _sendResetLink();
  }

  void _navigateToLogin() {
    Navigator.pop(context);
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
        child: SingleChildScrollView( // Add ScrollView to prevent overflow
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: MediaQuery.of(context).size.height -
                  MediaQuery.of(context).padding.top -
                  kToolbarHeight,
            ),
            child: IntrinsicHeight(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 40),
                    const Text(
                      'Forgot Password?',
                      style: AppTextStyles.heading,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _linkSent
                          ? 'We\'ve sent a password reset email to your address. Please check your inbox and follow the instructions to reset your password.'
                          : 'Don\'t worry! It occurs. Please enter the email address linked with your account.',
                      style: AppTextStyles.subheading,
                    ),
                    const SizedBox(height: 40),

                    // Show email input field only if link hasn't been sent
                    if (!_linkSent) ...[
                      CustomInputField(
                        hintText: 'Enter your email',
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        errorText: _errorText,
                        onChanged: (value) {
                          if (_errorText != null) {
                            setState(() {
                              _errorText = null;
                            });
                          }
                        },
                      ),
                      const SizedBox(height: 32),
                      CustomButton(
                        text: 'Send Reset Email',
                        onPressed: _sendResetLink,
                        isLoading: _isLoading,
                      ),
                    ],

                    // Show success state if link has been sent
                    if (_linkSent) ...[
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.primaryGreen.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.primaryGreen.withOpacity(0.3),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.check_circle,
                              color: AppColors.primaryGreen,
                              size: 24,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Email Sent!',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: ForgetPassColor.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Check your email: ${_emailController.text}',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: ForgetPassColor.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Instructions - Made more compact
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.blue.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.blue.withOpacity(0.2),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              'Next Steps:',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: ForgetPassColor.textPrimary,
                              ),
                            ),
                            SizedBox(height: 6),
                            Text(
                              '1. Check your email inbox (including spam folder)\n2. Click the reset link in the email\n3. Create your new password\n4. Return to login with your new password',
                              style: TextStyle(
                                fontSize: 12,
                                color: ForgetPassColor.textSecondary,
                                height: 1.3,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Resend button - Made more compact
                      OutlinedButton(
                        onPressed: _isLoading ? null : _resendLink,
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 45),
                          side: BorderSide(color: AppColors.primaryGreen),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: _isLoading
                            ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                            : Text(
                          'Resend Reset Email',
                          style: TextStyle(
                            color: AppColors.primaryGreen,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],

                    // Use Expanded to push content to bottom but allow scrolling
                    const Expanded(child: SizedBox()),

                    // Back to login link
                    Padding(
                      padding: const EdgeInsets.only(bottom: 20),
                      child: Center(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text(
                              'Remember Password? ',
                              style: TextStyle(
                                fontSize: 14,
                                color: ForgetPassColor.textSecondary,
                              ),
                            ),
                            GestureDetector(
                              onTap: _navigateToLogin,
                              child: const Text(
                                'Login',
                                style: ForgetPass.linkText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}