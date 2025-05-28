import 'package:flutter/material.dart';
import '../constants/colors.dart';
import '../constants/custom_button.dart';
import '../constants/otp_input_field.dart';
import '../constants/text_styles.dart';
import '../firebase/forgetpass.dart';
//import '../services/auth_service.dart'; // Import your auth service
import 'createnewpass.dart';

class OtpVerificationScreen extends StatefulWidget {
  final String email;

  const OtpVerificationScreen({
    Key? key,
    required this.email,
  }) : super(key: key);

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  final AuthService _authService = AuthService();
  String _otpValue = '';
  bool _isLoading = false;
  bool _isResending = false;
  String? _errorText;

  void _onOtpChanged(String value) {
    setState(() {
      _otpValue = value;
      _errorText = null;
    });
  }

  void _verifyOtp() async {
    if (_otpValue.length < 5) {
      setState(() {
        _errorText = 'Please enter complete OTP';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorText = null;
    });

    try {
      // Verify OTP with Firebase
      //await _authService.verifyOTP(widget.email, _otpValue);

      setState(() {
        _isLoading = false;
      });

      if (mounted) {
        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('OTP verified successfully'),
            backgroundColor: AppColors.primaryGreen,
          ),
        );

        // Navigate to create new password screen
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => CreateNewPasswordScreen(
              email: widget.email, // Pass email to the next screen
            ),
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorText = e.toString().replaceAll('Exception: ', '');
      });
    }
  }

  void _resendCode() async {
    setState(() {
      _isResending = true;
    });

    try {
      // Resend OTP
     // await _authService.sendOTPToEmail(widget.email);

      setState(() {
        _isResending = false;
        _otpValue = ''; // Clear current OTP
        _errorText = null;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('New OTP sent to your email'),
            backgroundColor: AppColors.primaryGreen,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isResending = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to resend OTP: ${e.toString().replaceAll('Exception: ', '')}'),
            backgroundColor: Colors.red,
          ),
        );
      }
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
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: MediaQuery.of(context).size.height -
                  kToolbarHeight -
                  MediaQuery.of(context).padding.top,
            ),
            child: IntrinsicHeight(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 40),
                  const Text(
                    'OTP Verification',
                    style: AppTextStyles.heading,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Enter the verification code we just sent to ${widget.email}',
                    style: AppTextStyles.subheading,
                  ),
                  const SizedBox(height: 40),
                  OtpInputField(
                    onChanged: _onOtpChanged,
                    length: 5,
                  ),
                  if (_errorText != null) ...[
                    const SizedBox(height: 16),
                    Center(
                      child: Text(
                        _errorText!,
                        style: const TextStyle(
                          color: Colors.red,
                          fontSize: 14,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                  const SizedBox(height: 32),
                  CustomButton(
                    text: 'Verify',
                    onPressed: _verifyOtp,
                    isLoading: _isLoading,
                    isEnabled: _otpValue.length == 5 && !_isLoading,
                  ),
                  const Spacer(),
                  Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'Didn\'t receive code? ',
                          style: TextStyle(
                            fontSize: 14,
                            color: ForgetPassColor.textSecondary,
                          ),
                        ),
                        GestureDetector(
                          onTap: _isResending ? null : _resendCode,
                          child: Text(
                            _isResending ? 'Resending...' : 'Resend',
                            style: ForgetPass.linkText.copyWith(
                              color: _isResending
                                  ? ForgetPassColor.textSecondary
                                  : ForgetPass.linkText.color,
                            ),
                          ),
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
      ),
    );
  }
}