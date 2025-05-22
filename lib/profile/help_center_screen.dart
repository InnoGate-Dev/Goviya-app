import 'package:flutter/material.dart';

class HelpCenterScreen extends StatelessWidget {
  const HelpCenterScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Help Center'),
        backgroundColor: const Color(0xFF5C8D69),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildHelpCard(
            'Frequently Asked Questions',
            'Find answers to common questions about the app.',
            Icons.question_answer,
            () {
              // Navigate to FAQ screen
            },
          ),
          const SizedBox(height: 16),
          _buildHelpCard(
            'Contact Support',
            'Get in touch with our support team.',
            Icons.support_agent,
            () {
              // Navigate to contact support screen
            },
          ),
          const SizedBox(height: 16),
          _buildHelpCard(
            'Report a Problem',
            'Report issues or bugs you encounter.',
            Icons.bug_report,
            () {
              // Navigate to report problem screen
            },
          ),
          const SizedBox(height: 16),
          _buildHelpCard(
            'User Guide',
            'Learn how to use the app with our guide.',
            Icons.menu_book,
            () {
              // Navigate to user guide screen
            },
          ),
        ],
      ),
    );
  }

  Widget _buildHelpCard(String title, String description, IconData icon, VoidCallback onTap) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5E9),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: const Color(0xFF5C8D69),
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: Colors.grey,
              ),
            ],
          ),
        ),
      ),
    );
  }
}