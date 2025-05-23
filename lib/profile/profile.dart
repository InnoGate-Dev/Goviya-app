import 'package:flutter/material.dart';
import 'package:goviya_app/component/floatnavbar.dart';
import 'package:goviya_app/profile/profile_screen.dart';

import 'accountdelete.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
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

                  // You can show a confirmation dialog or call delete logic here
                }
              },
              itemBuilder: (BuildContext context) => <PopupMenuEntry<int>>[
                PopupMenuItem<int>(
                  value: 1,
                  child: ListTile(
                    leading: const Icon(Icons.delete, color: Colors.red),
                    title: const Text('Delete Account'),
                  ),
                ),
              ],
            ),

          ],
        ),
        body: ProfileScreen(),
        bottomNavigationBar: NavBar(currentIndex: 3),
      ),
    );
  }
}