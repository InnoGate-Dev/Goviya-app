import 'package:flutter/material.dart';

class LanguageSelectionSheet extends StatelessWidget {
  const LanguageSelectionSheet({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Select Language',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          _buildLanguageOption(context, 'English', 'en', true),
          _buildLanguageOption(context, 'Spanish', 'es', false),
          _buildLanguageOption(context, 'French', 'fr', false),
          _buildLanguageOption(context, 'German', 'de', false),
          _buildLanguageOption(context, 'Chinese', 'zh', false),
        ],
      ),
    );
  }

  Widget _buildLanguageOption(BuildContext context, String language, String code, bool isSelected) {
    return InkWell(
      onTap: () {
        // Change language here
        Navigator.pop(context);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Expanded(
              child: Text(
                language,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            if (isSelected)
              const Icon(
                Icons.check_circle,
                color: Color(0xFF5C8D69),
              ),
          ],
        ),
      ),
    );
  }
}