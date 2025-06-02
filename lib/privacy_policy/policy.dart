// import statements remain unchanged
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Privacy Policy',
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
                      'Your privacy is important to us',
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
                      title: 'Last Updated: May 23, 2025',
                      content:
                      'This Privacy Policy explains how GOVIYA App collects, uses, and protects your data while using the app to manage and sell your harvests directly to buyers.',
                    ),

                    _PolicySection(
                      title: '1. Information We Collect',
                      content:
                      'We collect several types of information:\n\n'
                          '• Personal Information:\n'
                          '  - Email address (required for registration)\n'
                          '  - Full name\n'
                          '  - Contact number\n'
                          '  - NIC (National Identity Card)\n'
                          '  - Address, Province, District\n\n'
                          '• Agricultural Data:\n'
                          '  - Product name (banana, Green chili)\n'
                          '  - Quantity (kg)\n'
                          '  - Harvest pickup address\n\n'

                          '• Location Data:\n'
                          '  -Address provided by user',
                    ),

                    _PolicySection(
                      title: '2. Use of Your Data',
                      content:
                      'We use your data to:\n\n'
                          '• Create and manage your account\n'
                          '• Enable buyers to view and contact you\n'
                          '• Share your pickup address for harvest collection\n'
                          '• Improve the app and prevent fraud',
                    ),

                    _PolicySection(
                      title: '3. Data Sharing',
                      content:
                      'We do not sell your data. We may share information:\n\n'
                          '• With trusted services like Firebase (Google)\n'
                          '• With buyers (limited to contact and pickup info)\n'
                          '• With authorities when legally required\n'
                          '• With partners under strict agreements',
                    ),

                    _PolicySection(
                      title: '4. Security',
                      content:
                      'Your data is encrypted and stored on secure Firebase servers.\n\n'
                          'We use:\n'
                          '• SSL/TLS encryption\n'
                          '• Role-based access controls\n'
                          '• Secure authentication via Google Sign-In\n'
                          '• Regular security reviews',
                    ),

                    _PolicySection(
                      title: '5. Your Rights',
                      content:
                      'You have the right to:\n\n'
                          '• Access and update your information\n'
                          '• Delete your account and associated data\n'
                          '• Request data export\n'
                          '• Withdraw consent anytime\n\n'
                          'To make requests, contact: support@goviya.lk',
                    ),

                    _PolicySection(
                      title: '6. Data Retention',
                      content:
                      'We keep your data while your account is active and up to 6 months after deletion for audit. Anonymized data may be used for research.',
                    ),

                    _PolicySection(
                      title: '7. Children’s Privacy',
                      content:
                      'GOVIYA is not intended for children under 13. We do not knowingly collect data from minors.',
                    ),

                    _PolicySection(
                      title: '8. Updates to Policy',
                      content:
                      'We may update this Privacy Policy. Updates will be posted in-app and the “Last Updated” date will be changed accordingly.',
                    ),

                    // _PolicySection(
                    //   title: '9. Contact Us',
                    //   content:
                    //   'For questions or privacy concerns:\n\n'
                    //       '• Email: support@goviya.lk\n'
                    //       '• Phone: +94-77-XXXXXXX',
                    // ),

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
