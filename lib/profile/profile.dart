import 'package:flutter/material.dart';
import 'package:goviya_app/component/floatnavbar.dart';
import 'package:goviya_app/profile/profile_screen.dart';
import 'accountdelete.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Padding(
          padding: EdgeInsets.only(left: 8.0),
          child: Text(
            "Profile",
            style: TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        actions: [
          PopupMenuButton<int>(
            icon: const Icon(Icons.settings, color: Colors.black),
            onSelected: (value) {
              if (value == 1) {
                // Handle Delete Account action
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (context) => DeleteAccountScreen()),
                );
              }
            },
            itemBuilder: (BuildContext context) => <PopupMenuEntry<int>>[
              const PopupMenuItem<int>(
                value: 1,
                child: ListTile(
                  leading: Icon(Icons.delete, color: Colors.red),
                  title: Text('Delete Account'),
                ),
              ),
            ],
          ),
        ],
      ),
      body: Stack(
        children: [
          const ProfileScreen(),
          const SizedBox(height: 80), // Extra space to avoid overlap with floating nav
          const NavBar(currentIndex: 3),
        ],
      ),
    );
  }
}