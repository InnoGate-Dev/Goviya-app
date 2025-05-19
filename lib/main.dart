import 'package:flutter/material.dart';

import 'login.dart';

void main() {
  runApp(const GoviyaApp());
}

class GoviyaApp extends StatelessWidget {
  const GoviyaApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Animated Login',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        fontFamily: 'Poppins',
      ),
      home: const LoginScreen(),
    );
  }
}

