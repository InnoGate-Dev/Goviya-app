import 'package:flutter/material.dart';

class UserGuideScreen extends StatefulWidget {
  const UserGuideScreen({Key? key}) : super(key: key);

  @override
  State<UserGuideScreen> createState() => _UserGuideScreenState();
}

class _UserGuideScreenState extends State<UserGuideScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final List<GuideSection> _guideSections = [
    GuideSection(
      title: 'Getting Started',
      icon: Icons.play_circle_outline,
      color: const Color(0xFF4CAF50),
      steps: [
        GuideStep(
          title: 'Create Your Account',
          description: 'Sign up with your email address and create a secure password.',
          icon: Icons.person_add_outlined,
          details: 'Tap "Sign Up" on the welcome screen, enter your email, create a password with at least 8 characters including numbers and symbols, then verify your email address.',
        ),
        GuideStep(
          title: 'Complete Your Profile',
          description: 'Add your personal information and preferences.',
          icon: Icons.edit_outlined,
          details: 'Go to Settings > Profile to add your name, profile picture, and customize your preferences for a personalized experience.',
        ),
        GuideStep(
          title: 'Explore the Interface',
          description: 'Familiarize yourself with the main features and navigation.',
          icon: Icons.explore_outlined,
          details: 'Take a tour of the main dashboard, navigation menu, and key features. Look for the help tooltips on your first visit.',
        ),
      ],
    ),
    GuideSection(
      title: 'Core Features',
      icon: Icons.stars_outlined,
      color: const Color(0xFF2196F3),
      steps: [
        GuideStep(
          title: 'Main Dashboard',
          description: 'Your central hub for all activities and quick actions.',
          icon: Icons.dashboard_outlined,
          details: 'The dashboard shows your recent activity, quick stats, and shortcuts to frequently used features. Customize it by dragging widgets.',
        ),
        GuideStep(
          title: 'Data Management',
          description: 'Learn how to add, edit, and organize your information.',
          icon: Icons.storage_outlined,
          details: 'Use the "+" button to add new items. Long-press any item to edit or delete it. Use folders and tags to organize your data efficiently.',
        ),
        GuideStep(
          title: 'Search & Filter',
          description: 'Quickly find what you\'re looking for with powerful search.',
          icon: Icons.search_outlined,
          details: 'Use the search bar at the top of any list. Apply filters by date, category, or custom tags. Save frequent searches for quick access.',
        ),
        GuideStep(
          title: 'Sharing & Collaboration',
          description: 'Share your work and collaborate with others.',
          icon: Icons.share_outlined,
          details: 'Tap the share button on any item to send it via email, message, or other apps. Invite collaborators through Settings > Sharing.',
        ),
      ],
    ),
    GuideSection(
      title: 'Advanced Tips',
      icon: Icons.lightbulb_outline,
      color: const Color(0xFFFF9800),
      steps: [
        GuideStep(
          title: 'Keyboard Shortcuts',
          description: 'Speed up your workflow with quick shortcuts.',
          icon: Icons.keyboard_outlined,
          details: 'Common shortcuts: Ctrl+N (new item), Ctrl+F (search), Ctrl+S (save), Ctrl+Z (undo). Long-press menu items to see more shortcuts.',
        ),
        GuideStep(
          title: 'Backup & Sync',
          description: 'Keep your data safe and synchronized across devices.',
          icon: Icons.cloud_sync_outlined,
          details: 'Enable automatic backup in Settings > Data & Privacy. Your data syncs in real-time when connected to the internet.',
        ),
        GuideStep(
          title: 'Customization',
          description: 'Personalize the app to match your workflow.',
          icon: Icons.palette_outlined,
          details: 'Change themes, rearrange menu items, create custom categories, and set up automation rules in Settings > Customization.',
        ),
        GuideStep(
          title: 'Performance Optimization',
          description: 'Keep the app running smoothly with these tips.',
          icon: Icons.speed_outlined,
          details: 'Regularly clear cache, close unused tabs, update to the latest version, and restart the app weekly for optimal performance.',
        ),
      ],
    ),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _guideSections.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF9),
      appBar: AppBar(
        title: const Text(
          'User Guide',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(0xFF5C8D69),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          indicatorWeight: 3,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white.withOpacity(0.7),
          tabs: _guideSections.map((section) {
            return Tab(
              icon: Icon(section.icon, size: 20),
              text: section.title,
            );
          }).toList(),
        ),
      ),
      body: Column(
        children: [
          // Header Section
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF5C8D69), Color(0xFF4A7C59)],
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  const Text(
                    'Learn how to use the app',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Step-by-step guides to help you get the most out of our app',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white.withOpacity(0.9),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: _guideSections.map((section) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Section Header
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: section.color.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: section.color.withOpacity(0.2),
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: section.color.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                section.icon,
                                color: section.color,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    section.title,
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF2D3748),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${section.steps.length} steps',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Steps
                      ...section.steps.asMap().entries.map((entry) {
                        final index = entry.key;
                        final step = entry.value;
                        return _buildStepCard(step, index + 1, section.color);
                      }).toList(),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepCard(GuideStep step, int stepNumber, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          leading: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: color.withOpacity(0.3)),
            ),
            child: Center(
              child: Text(
                stepNumber.toString(),
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ),
          title: Text(
            step.title,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: Color(0xFF2D3748),
              fontSize: 16,
            ),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              step.description,
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 14,
              ),
            ),
          ),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        step.icon,
                        color: color,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        step.details,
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
            ),
          ],
        ),
      ),
    );
  }

}

class GuideSection {
  final String title;
  final IconData icon;
  final Color color;
  final List<GuideStep> steps;

  GuideSection({
    required this.title,
    required this.icon,
    required this.color,
    required this.steps,
  });
}

class GuideStep {
  final String title;
  final String description;
  final String details;
  final IconData icon;

  GuideStep({
    required this.title,
    required this.description,
    required this.details,
    required this.icon,
  });
}