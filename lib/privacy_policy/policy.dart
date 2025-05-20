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
              // Header with icon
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

              // Privacy Policy Content in a scrollable container
              Expanded(
                child: ListView(
                  children: const [
                    _PolicySection(
                      title: 'Last Updated: May 20, 2025',
                      content: 'This Privacy Policy describes Our policies and procedures on the collection, '
                          'use and disclosure of Your information when You use the Service and tells '
                          'You about Your privacy rights and how the law protects You.',
                    ),

                    _PolicySection(
                      title: '1. Information We Collect',
                      content: 'We collect several different types of information for various purposes to provide '
                          'and improve our Service to you:\n\n'
                          '• Personal Data: While using our Service, we may ask you to provide us with '
                          'certain personally identifiable information that can be used to contact or '
                          'identify you. This may include, but is not limited to:\n'
                          '  - Email address\n'
                          '  - First name and last name\n'
                          '  - Phone number\n'
                          '  - Address, State, Province, ZIP/Postal code, City\n'
                          '  - Date of birth\n'
                          '  - National identity card details\n\n'
                          '• Location Data: We may use and store information about your location if you '
                          'give us permission to do so. We use this data to provide features of our '
                          'Service and to improve and customize our Service.',
                    ),

                    _PolicySection(
                      title: '2. Use of Your Personal Data',
                      content: 'The Company may use Personal Data for the following purposes:\n\n'
                          '• To provide and maintain our Service\n'
                          '• To manage Your Account\n'
                          '• To contact You regarding updates or informative communications related to '
                          'the functionalities, products or contracted services\n'
                          '• To provide You with news, special offers and general information about other '
                          'goods, services and events which we offer\n'
                          '• To manage Your requests and attend and manage Your plant care needs',
                    ),

                    _PolicySection(
                      title: '3. Disclosure of Your Personal Data',
                      content: 'We may share Your personal information in the following situations:\n\n'
                          '• With Service Providers: We may share Your personal information with Service '
                          'Providers to monitor and analyze the use of our Service, or to contact You.\n'
                          '• For business transfers: We may share or transfer Your personal information in '
                          'connection with, or during negotiations of, any merger, sale of Company assets, '
                          'financing, or acquisition of all or a portion of Our business to another company.\n'
                          '• With Your consent: We may disclose Your personal information for any other '
                          'purpose with Your consent.',
                    ),

                    _PolicySection(
                      title: '4. Security of Your Personal Data',
                      content: 'The security of Your Personal Data is important to Us, but remember that no method '
                          'of transmission over the Internet, or method of electronic storage is 100% secure. '
                          'While We strive to use commercially acceptable means to protect Your Personal Data, '
                          'We cannot guarantee its absolute security.',
                    ),

                    _PolicySection(
                      title: '5. Children\'s Privacy',
                      content: 'Our Service does not address anyone under the age of 13. We do not knowingly collect '
                          'personally identifiable information from anyone under the age of 13. If You are a '
                          'parent or guardian and You are aware that Your child has provided Us with Personal '
                          'Data, please contact Us.',
                    ),

                    _PolicySection(
                      title: '6. Links to Other Websites',
                      content: 'Our Service may contain links to other websites that are not operated by Us. If You '
                          'click on a third party link, You will be directed to that third party\'s site. We '
                          'strongly advise You to review the Privacy Policy of every site You visit.',
                    ),

                    _PolicySection(
                      title: '7. Changes to this Privacy Policy',
                      content: 'We may update Our Privacy Policy from time to time. We will notify You of any changes '
                          'by posting the new Privacy Policy on this page and updating the "Last updated" date.',
                    ),

                    _PolicySection(
                      title: '8. Contact Us',
                      content: 'If you have any questions about this Privacy Policy, You can contact us:\n\n'
                          '• By email: privacy@plantapp.com\n'
                          '• By visiting our website: www.plantapp.com/contact',
                    ),

                    SizedBox(height: 40),
                  ],
                ),
              ),

              // Accept Button
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16.0),
                child: SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () {
                      // Handle acceptance of privacy policy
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