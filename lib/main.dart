// lib/main.dart
// ... existing imports
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:goviya_app/startup.dart';
import 'package:goviya_app/util/NotificationProvider.dart';
import 'package:provider/provider.dart'; // Add this import
import 'firebase_options.dart';
import 'home/notification.dart';
import 'l10n/app_localizations.dart';
import 'models/notification.dart';
import 'notification_service.dart'; // Assuming this path


// Define a global key for the NavigatorState
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  print('Handling a background message: ${message.messageId}');
  print('Background message: ${message.notification?.title}');

  // Add the notification to the singleton NotificationProvider
  final appNotification = AppNotification.fromRemoteMessage(message);
  NotificationProvider().addNotification(appNotification);
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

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

  @override
  void initState() {
    super.initState();
    // Handle initial message when the app was terminated and opened via notification
    FirebaseMessaging.instance.getInitialMessage().then((message) {
      if (message != null) {
        final appNotification = AppNotification.fromRemoteMessage(message);
        NotificationProvider().addNotification(appNotification);
        // Navigate if needed when app starts from terminated state by notification tap
        if (navigatorKey.currentState != null) {
          navigatorKey.currentState!.push(MaterialPageRoute(builder: (context) => const NotificationScreen()));
        }
      }
    });

    // Handle messages when the app is in the foreground
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      final appNotification = AppNotification.fromRemoteMessage(message);
      NotificationProvider().addNotification(appNotification);
      // Optionally show a snackbar or dialog for foreground notifications
      // if (navigatorKey.currentContext != null) {
      //   ScaffoldMessenger.of(navigatorKey.currentContext!).showSnackBar(
      //     SnackBar(content: Text('New Notification: ${appNotification.title}')),
      //   );
      // }
    });

    // Handle notification taps when app is in background/terminated
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      final appNotification = AppNotification.fromRemoteMessage(message);
      NotificationProvider().addNotification(appNotification);
      if (navigatorKey.currentState != null) {
        navigatorKey.currentState!.push(MaterialPageRoute(builder: (context) => const NotificationScreen()));
      }
    });
  }

  void setLocale(Locale newLocale) {
    if (_locale == newLocale) return;
    setState(() {
      _locale = newLocale;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<NotificationProvider>.value(
      // Use .value to provide the singleton instance of NotificationProvider
      value: NotificationProvider(),
      child: MaterialApp(
        navigatorKey: navigatorKey, // Assign the global key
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
        home: const Startup(), // Startup and all its children will now have access
      ),
    );
  }
}