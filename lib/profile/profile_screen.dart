import 'package:flutter/material.dart';
import 'edit_profile_screen.dart';
import 'account_settings_screen.dart';
import 'language_selection_sheet.dart';
import 'help_center_screen.dart';
import 'about_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // Sample user data - in a real app, this would come from your user service/provider
  final Map<String, dynamic> _userData = {
    'name': 'John Doe',
    'email': 'johndoe@example.com',
    'contact':'+94433242345',
    'profileImage': './assets/images/ChatGPT_Image_May_21__2025__11_20_22_AM-removebg-preview.png',
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Profile Header
            _buildProfileHeader(),

            // Settings Options
            const SizedBox(height: 20),
            _buildSettingsSection(),
          ],
        ),
      ),
    );
  }
  Widget _buildProfileHeader() {
    return Card(
      elevation: 4, // Adds shadow for the floating effect
      color: const Color(0xFF5C8D69), // Maintains the original background color
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15), // Rounded corners on all sides
      ),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8), // Lifts the card off the edges
      child: Padding(
        padding: const EdgeInsets.all(16), // Increased padding for better spacing
        child: Row(
          children: [
            // Profile Image
            CircleAvatar(
              radius: 40,
              backgroundColor: Colors.white,
              child: ClipOval(
                child: Image.asset(
                  _userData['profileImage'],
                  width: 80,
                  height: 80,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => const Icon(Icons.person, size: 50),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // User Name
                  Text(
                    _userData['name'],
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4), // Small gap between text elements
                  // User Email
                  Text(
                    _userData['email'],
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 4), // Small gap between text elements
                  // User Contact
                  Text(
                    _userData['contact'],
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildSettingsSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Account Settings
          _buildSettingItem(
            icon: Icons.person,
            title: 'Account Settings',
            onTap: () => _navigateToAccountSettings(),
          ),

          // Language
          _buildSettingItem(
            icon: Icons.language,
            title: 'Language',
            onTap: () => _showLanguageSelection(),
          ),

          // Help
          _buildSettingItem(
            icon: Icons.help_outline,
            title: 'Help',
            onTap: () => _navigateToHelpCenter(),
          ),

          // About
          _buildSettingItem(
            icon: Icons.info_outline,
            title: 'About',
            onTap: () => _navigateToAbout(),
          ),

          // Logout
          _buildSettingItem(
            icon: Icons.logout,
            title: 'Logout',
            onTap: () => _confirmLogout(),
            showDivider: false,
          ),
        ],
      ),
    );
  }

  Widget _buildSettingItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool showDivider = true,
  }) {
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F5E9),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    icon,
                    color: const Color(0xFF5C8D69),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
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
        if (showDivider)
          const Divider(height: 1),
      ],
    );
  }

  // Navigation Methods
  void _navigateToEditProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const EditProfileScreen()),
    );
  }

  void _navigateToAccountSettings() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AccountSettingsScreen()),
    );
  }

  void _showLanguageSelection() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => const LanguageSelectionSheet(),
    );
  }

  void _navigateToHelpCenter() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const HelpCenterScreen()),
    );
  }

  void _navigateToAbout() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AboutScreen()),
    );
  }

  void _confirmLogout() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Logout'),
          content: const Text('Are you sure you want to logout?'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                // Handle logout here
                // In a real app, you would call your auth service
                // Then navigate to login screen

                // For example:
                // AuthService.logout().then((_) {
                //   Navigator.of(context).pushAndRemoveUntil(
                //     MaterialPageRoute(builder: (context) => LoginScreen()),
                //     (route) => false,
                //   );
                // });
              },
              child: const Text('Logout', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }
}