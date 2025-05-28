import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class TermsAndConditionsScreen extends StatelessWidget {
  const TermsAndConditionsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Terms and Conditions',
          style: TextStyle(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
        systemOverlayStyle: SystemUiOverlayStyle.dark,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEDF7ED),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.shield,
                      color: Color(0xFF5C8D69),
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Expanded(
                    child: Text(
                      'Important: Read Before Using',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Expanded(
                child: ListView(
                  children: const [
                    _PolicySection(
                      title: '1. Introduction',
                      content: 'Welcome to [App Name], a platform that connects farmers directly with consumers to facilitate the sale of fresh, locally grown agricultural products. By using our app, you agree to comply with these Terms and Conditions ("Terms"). If you do not agree with these Terms, please do not use our app.',
                    ),
                    _PolicySection(
                      title: '2. Account Registration',
                      content: 'To access certain features, such as listing products or making purchases, you must create an account. You agree to provide accurate, current, and complete information during registration and maintain the confidentiality of your account credentials.',
                    ),
                    _PolicySection(
                      title: '3. Use of the App',
                      content: 'You agree to use the App only for lawful purposes and in accordance with these Terms. Prohibited activities include engaging in illegal or fraudulent activities, posting abusive or defamatory content, or interfering with the App’s functionality.',
                    ),
                    _PolicySection(
                      title: '4. Farmer and Consumer Responsibilities',
                      content: 'Farmers: You represent that you are the producer or authorized seller of listed products and that they comply with all applicable laws. Consumers: You agree to purchase products only from listed farmers and comply with their terms regarding payment and delivery.',
                    ),
                    _PolicySection(
                      title: '5. Payments',
                      content: 'All transactions are processed through our designated payment system. You must provide accurate billing information. We are not responsible for issues arising from payment processing, which is governed by the payment processor’s terms.',
                    ),
                    _PolicySection(
                      title: '6. Intellectual Property',
                      content: 'The App and its content are owned by [Your Company Name] and protected by intellectual property laws. You may not reproduce or distribute content without our consent.',
                    ),
                    _PolicySection(
                      title: '7. User-Generated Content',
                      content: 'If you post reviews or ratings, you are responsible for your content and grant [Your Company Name] a license to use it. We may remove content that violates these Terms.',
                    ),
                    _PolicySection(
                      title: '8. Privacy',
                      content: 'Your use of the App is governed by our Privacy Policy, which details how we collect, use, and protect your personal information.',
                    ),
                    _PolicySection(
                      title: '9. Limitation of Liability',
                      content: 'To the fullest extent permitted by law, [Your Company Name] shall not be liable for indirect or consequential damages arising from your use of the App.',
                    ),
                    _PolicySection(
                      title: '10. Disclaimers and Warranties',
                      content: 'The App is provided "as is" without warranties. We do not guarantee uninterrupted or error-free operation.',
                    ),
                    _PolicySection(
                      title: '11. Governing Law',
                      content: 'These Terms are governed by the laws of [Your Jurisdiction]. Disputes will be resolved through [specify method, e.g., arbitration].',
                    ),
                    _PolicySection(
                      title: '12. Changes to Terms',
                      content: 'We may update these Terms at any time. Continued use of the App constitutes acceptance of the updated Terms.',
                    ),
                    _PolicySection(
                      title: '13. Termination',
                      content: 'We may suspend or terminate your access to the App for violations of these Terms. Upon termination, your account data may be deleted.',
                    ),
                    _PolicySection(
                      title: '14. Contact Us',
                      content: 'For questions about these Terms, contact us at: [Your Email Address] or [Your Website Contact Page].',
                    ),
                    SizedBox(height: 40),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16.0),
                child: SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop(true);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF5C8D69),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'I Understand',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PolicySection extends StatelessWidget {
  final String title;
  final String content;

  const _PolicySection({
    Key? key,
    required this.title,
    required this.content,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          content,
          style: const TextStyle(
            fontSize: 14,
            color: Colors.black87,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}