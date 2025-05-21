import 'package:flutter/material.dart';
import 'package:goviya_app/component/floatnavbar.dart';
import 'package:goviya_app/profile/profile_screen.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        appBar: AppBar(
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
            IconButton(
              icon: const Icon(Icons.settings, color: Colors.black),
              onPressed: () {
                // Settings icon action
              },
            ),
          ],
        ),
        body: ProfileScreen(),
        bottomNavigationBar: NavBar(currentIndex: 3),
      ),
    );
  }
}