import 'package:flutter/material.dart';
//import 'package:goviya_app/home/ad_banner.dart';
import 'package:goviya_app/home/dashboard.dart';
//import 'package:goviya_app/home/recent_activities_section.dart';
import 'package:goviya_app/component/floatnavbar.dart';
import 'package:goviya_app/home/recentactivities.dart';

import 'banner.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100], // Light background matching components
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Padding(
          padding: EdgeInsets.only(left: 8.0),
          child: Text(
            "Home",
            style: TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications, color: Colors.black),
            onPressed: () {
              // TODO: Implement notification action
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AdBanner(), // Carousel banner
            const SizedBox(height: 8.0),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10.0),
              child: const Text(
                'Dashboard',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ),
            const SizedBox(height: 4.0),
            const Dashboard(), // Grid of stats
            const SizedBox(height: 4.0),
            const RecentActivitiesSection(), // Recent activities
            const SizedBox(height: 16.0), // Extra padding at the bottom
          ],
        ),
      ),
      bottomNavigationBar: const NavBar(currentIndex: 0),
    );
  }
}