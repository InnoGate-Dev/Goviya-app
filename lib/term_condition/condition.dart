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
                      title: 'Last Updated: May 23, 2025',
                      content:
                      'Please read these Terms & Conditions carefully before using GOVIYA App. By accessing or using the App, you agree to be bound by these Terms.',
                    ),
                    _PolicySection(
                      title: '1. Acceptance of Terms',
                      content:
                      'By installing, accessing, or using GOVIYA App, you confirm that you have read, understood, and agree to these Terms and our Privacy Policy. You must be at least 12 years old to use the App.',
                    ),
                    _PolicySection(
                      title: '2. License Grant',
                      content:
                      'We grant you a limited, non-exclusive, non-transferable, revocable license to use the App for your personal, non-commercial agricultural use in accordance with these Terms.',
                    ),
                    _PolicySection(
                      title: '3. Intellectual Property Ownership',
                      content:
                      'All content and functionality in the App are owned by GOVIYA App and protected by intellectual property laws. You may not copy, reproduce, distribute, or create derivative works without permission.',
                    ),
                    _PolicySection(
                      title: '4. User Conduct',
                      content:
                      'You agree not to use the App unlawfully, hack servers, or interfere with operations. Breaches may be prosecuted under Sri Lanka’s Computer Crimes Act No. 24 of 2007, with penalties up to LKR 300,000 and/or 5 years imprisonment.',
                    ),
                    _PolicySection(
                      title: '5. Account Termination',
                      content:
                      'We may suspend or terminate your access without notice for violations of these Terms. Upon termination, your rights to use the App cease immediately.',
                    ),
                    _PolicySection(
                      title: '6. Disclaimers of Warranties',
                      content:
                      'The App is provided "AS IS" and "AS AVAILABLE" with no warranties. We do not guarantee uninterrupted, secure, or error-free use.',
                    ),
                    _PolicySection(
                      title: '7. Limitation of Liability',
                      content:
                      'To the fullest extent allowed by law, GOVIYA App is not liable for indirect, incidental, or consequential damages arising from use of the App.',
                    ),
                    _PolicySection(
                      title: '8. Indemnification',
                      content:
                      'You agree to indemnify and hold harmless GOVIYA App from claims, damages, or expenses arising from your breach of these Terms.',
                    ),
                    _PolicySection(
                      title: '9. Governing Law & Dispute Resolution',
                      content:
                      'These Terms are governed by Sri Lankan law. Any disputes shall be resolved in the courts of Colombo, Sri Lanka.',
                    ),
                    _PolicySection(
                      title: '10. Regulatory Compliance & Government Penalties',
                      content:
                      'You and GOVIYA App must comply with the PDPA No. 9 of 2022. Non-compliance can result in fines up to LKR 10,000,000. Breaches of the Computer Crimes Act can lead to legal prosecution.',
                    ),
                    _PolicySection(
                      title: '11. Modifications to Terms',
                      content:
                      'We may update these Terms at any time. Continued use of the App indicates your acceptance of the new Terms.',
                    ),
                    // _PolicySection(
                    //   title: '12. Contact Us',
                    //   content:
                    //   'For any questions regarding these Terms:\n\n'
                    //       '• Email: support@goviya.lk\n'
                    //       '• Website: www.goviya.lk\n'
                    //       '• Contact No: +94-77-XXXXXXX\n'
                    //       '• Facebook: facebook.com/goviyasl\n'
                    //       '• Instagram: instagram.com/goviya_app\n'
                    //       '• LinkedIn: linkedin.com/company/goviyapp',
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
