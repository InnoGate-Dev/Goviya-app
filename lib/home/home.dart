import 'package:flutter/material.dart';
import 'package:goviya_app/component/floatnavbar.dart';

import 'banner.dart';
import 'dashboard.dart';

class HomePage extends StatelessWidget {
  const HomePage({Key? key}) : super(key: key);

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
              "Home",
              style: TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.bold,
              ),
            ),
            ),
          // centerTitle: true,
          actions: [
            IconButton(
              icon: const Icon(Icons.notifications, color: Colors.black),
              onPressed: () {
          // Notification icon action
              },
            ),
          ],
        ),

        body: Column(
          children: [
            Dashboard(),
            AdBanner(),
          ],
        ),
        bottomNavigationBar: NavBar(currentIndex: 0),
      ),
    );
  }
}
