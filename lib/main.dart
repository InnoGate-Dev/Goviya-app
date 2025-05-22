import 'package:flutter/material.dart';
import 'package:goviya_app/startup.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Future.delayed(Duration(seconds: 2)); // optional delay
  runApp(GoviyaApp());
}


class GoviyaApp extends StatelessWidget {
  const GoviyaApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Goviya mobile app',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        fontFamily: 'Poppins',
      ),
      home: const Startup(),
    );
  }
}

