import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:goviya_app/component/floatnavbar.dart';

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
        body: Stack(
          children: [
            const Center(child: Text("Home Page Content")),
            Positioned(
              left: 16,
              right: 16,
              bottom: 16,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 8,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        bottomNavigationBar: NavBar(),
      ),
    );
  }
}
