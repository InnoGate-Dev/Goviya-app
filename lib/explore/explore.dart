import 'package:flutter/material.dart';
import 'package:goviya_app/component/floatnavbar.dart';

import 'advertisement.dart';

class ExplorePage extends StatelessWidget {
  const ExplorePage({Key? key}) : super(key: key);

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
              "Explore",
              style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        body: Stack(
          children: [
            BleDeviceScreen(),
          ],
        ),
        bottomNavigationBar: NavBar(currentIndex: 1),
      ),
    );
  }
}
