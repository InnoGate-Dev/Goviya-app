import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:goviya_app/component/floatnavbar.dart';

class AppContent extends StatelessWidget {
  const AppContent({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        fontFamily: 'Poppins',
      ),
      home: Scaffold(

        bottomNavigationBar: NavBar(),
      )
    );
  }
}

