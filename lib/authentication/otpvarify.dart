import 'package:flutter/material.dart';
import '../constants/colors.dart';
import '../constants/custom_button.dart';
import '../constants/otp_input_field.dart';
import '../constants/text_styles.dart';
// import '../widgets/custom_button.dart';
// import '../widgets/otp_input_field.dart';
// import 'create_new_password_screen.dart';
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
  String _otpValue = '';
  bool _isLoading = false;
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

    // Simulate API call
    await Future.delayed(const Duration(seconds: 2));

    setState(() {
      _isLoading = false;
    });

    if (mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const CreateNewPasswordScreen(),
        ),
      );
    }
  }

  void _resendCode() async {
    // Simulate resend API call
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('OTP sent successfully'),
        backgroundColor: AppColors.primaryGreen,
      ),
    );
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
                    'Enter the verification code we just sent on your email address.',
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
                      ),
                    ),
                  ],
                  const SizedBox(height: 32),
                  CustomButton(
                    text: 'Verify',
                    onPressed: _verifyOtp,
                    isLoading: _isLoading,
                    isEnabled: _otpValue.length == 5,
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
                          onTap: _resendCode,
                          child: const Text(
                            'Resend',
                            style: ForgetPass.linkText,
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

