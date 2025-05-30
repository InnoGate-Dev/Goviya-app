// lib/main.dart
import 'package:flutter/material.dart';
import 'package:goviya_app/startup.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
// CHANGE THIS LINE: from package:flutter_gen/gen_l10n/app_localizations.dart
// TO THIS:
import 'package:goviya_app/l10n/app_localizations.dart'; // Corrected import path

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const GoviyaApp());
}

class GoviyaApp extends StatefulWidget {
  const GoviyaApp({super.key});

  static _GoviyaAppState? of(BuildContext context) => context.findAncestorStateOfType<_GoviyaAppState>();

  @override
  State<GoviyaApp> createState() => _GoviyaAppState();
}

class _GoviyaAppState extends State<GoviyaApp> {
  Locale _locale = const Locale('en', '');

  void setLocale(Locale newLocale) {
    if (_locale == newLocale) return;
    setState(() {
      _locale = newLocale;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Goviya mobile app',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        fontFamily: 'Poppins',
      ),
      localizationsDelegates: const [
        AppLocalizations.delegate, // Your app's generated localization delegate
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en', ''),
        Locale('ta', ''),
        Locale('si', ''),
      ],
      locale: _locale,
      home: const Startup(),
    );
  }
}