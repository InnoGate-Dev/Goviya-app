import 'package:flutter/material.dart';

class FAQScreen extends StatefulWidget {
  const FAQScreen({Key? key}) : super(key: key);

  @override
  State<FAQScreen> createState() => _FAQScreenState();
}

class _FAQScreenState extends State<FAQScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<FAQItem> _filteredFAQs = [];

  final List<FAQItem> _allFAQs = [
    FAQItem(
      category: 'Account',
      question: 'How do I create an account?',
      answer: 'To create an account, tap on "Sign Up" on the login screen, enter your email address, create a secure password, and verify your email address through the link sent to your inbox.',
    ),
    FAQItem(
      category: 'Account',
      question: 'I forgot my password. How can I reset it?',
      answer: 'On the login screen, tap "Forgot Password", enter your email address, and follow the instructions in the password reset email we\'ll send you.',
    ),
    FAQItem(
      category: 'Account',
      question: 'How do I change my profile information?',
      answer: 'Go to Settings > Profile, then tap on any field you want to edit. Don\'t forget to save your changes.',
    ),
    FAQItem(
      category: 'Features',
      question: 'How do I use the main feature?',
      answer: 'Navigate to the main screen, tap the action button, and follow the step-by-step guide that appears. You can also check our User Guide for detailed instructions.',
    ),
    FAQItem(
      category: 'Features',
      question: 'Can I sync my data across devices?',
      answer: 'Yes! Once you\'re logged in, your data automatically syncs across all your devices. Make sure you\'re connected to the internet for real-time syncing.',
    ),
    FAQItem(
      category: 'Billing',
      question: 'How do I upgrade to premium?',
      answer: 'Go to Settings > Subscription, choose your preferred plan, and complete the payment process. Premium features will be activated immediately.',
    ),
    FAQItem(
      category: 'Billing',
      question: 'Can I cancel my subscription?',
      answer: 'Yes, you can cancel anytime in Settings > Subscription > Manage Subscription. You\'ll continue to have premium access until the end of your billing period.',
    ),
    FAQItem(
      category: 'Technical',
      question: 'The app is running slowly. What should I do?',
      answer: 'Try closing and reopening the app, ensure you have the latest version installed, and restart your device if needed. Contact support if the issue persists.',
    ),
    FAQItem(
      category: 'Technical',
      question: 'How do I update the app?',
      answer: 'Check your device\'s app store for available updates. Enable automatic updates to always have the latest version with new features and bug fixes.',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _filteredFAQs = _allFAQs;
  }

  void _filterFAQs(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredFAQs = _allFAQs;
      } else {
        _filteredFAQs = _allFAQs.where((faq) {
          return faq.question.toLowerCase().contains(query.toLowerCase()) ||
              faq.answer.toLowerCase().contains(query.toLowerCase()) ||
              faq.category.toLowerCase().contains(query.toLowerCase());
        }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final categories = _filteredFAQs.map((faq) => faq.category).toSet().toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF9),
      appBar: AppBar(
        title: const Text(
          'FAQ',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(0xFF5C8D69),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Column(
        children: [
          // Search Section
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF5C8D69), Color(0xFF4A7C59)],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Frequently Asked Questions',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: _filterFAQs,
                    decoration: InputDecoration(
                      hintText: 'Search for answers...',
                      prefixIcon: const Icon(Icons.search, color: Color(0xFF5C8D69)),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _filterFAQs('');
                        },
                      )
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // FAQ Content
          Expanded(
            child: _filteredFAQs.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final category = categories[index];
                final categoryFAQs = _filteredFAQs
                    .where((faq) => faq.category == category)
                    .toList();

                return _buildCategorySection(category, categoryFAQs);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No FAQs found',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Try searching with different keywords',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategorySection(String category, List<FAQItem> faqs) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 12, top: 8),
          child: Text(
            category,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2D3748),
            ),
          ),
        ),
        ...faqs.map((faq) => _buildFAQCard(faq)).toList(),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildFAQCard(FAQItem faq) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          title: Text(
            faq.question,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: Color(0xFF2D3748),
            ),
          ),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Text(
                faq.answer,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[700],
                  height: 1.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FAQItem {
  final String category;
  final String question;
  final String answer;

  FAQItem({
    required this.category,
    required this.question,
    required this.answer,
  });
}