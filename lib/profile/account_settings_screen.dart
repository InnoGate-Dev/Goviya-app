import 'package:flutter/material.dart';

class AccountSettingsScreen extends StatelessWidget {
  const AccountSettingsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Account Settings'),
        backgroundColor: const Color(0xFF5C8D69),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSettingsCard(
            context,
            title: 'Change Password',
            icon: Icons.lock_outline,
            onTap: () {
              // Navigate to change password screen
            },
          ),
          const SizedBox(height: 16),
          _buildSettingsCard(
            context,
            title: 'Privacy Settings',
            icon: Icons.visibility_off,
            onTap: () {
              // Navigate to privacy settings
            },
          ),
          const SizedBox(height: 16),
          _buildSettingsCard(
            context,
            title: 'Notification Settings',
            icon: Icons.notifications_none,
            onTap: () {
              // Navigate to notification settings
            },
          ),
          const SizedBox(height: 16),
          _buildSettingsCard(
            context, 
            title: 'Delete Account',
            icon: Icons.delete_outline,
            iconColor: Colors.red,
            onTap: () {
              // Show delete account confirmation
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsCard(BuildContext context, {
    required String title,
    required IconData icon,
    required VoidCallback onTap,
    Color iconColor = const Color(0xFF5C8D69),
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Icon(icon, color: iconColor, size: 28),
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
}