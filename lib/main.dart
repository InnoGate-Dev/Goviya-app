// lib/main.dart
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:goviya_app/startup.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:goviya_app/l10n/app_localizations.dart';
// ADD THIS IMPORT - Create this file as shown in the guide
import 'notification_service.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  print('Handling a background message: ${message.messageId}');
  print('Background message: ${message.notification?.title}');
  // TODO: save or process the message as needed
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // SET UP BACKGROUND MESSAGE HANDLER (you already had this, just moved it here)
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  // INITIALIZE NOTIFICATION SERVICE
  await NotificationService.initialize();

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
        AppLocalizations.delegate,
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