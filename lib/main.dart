// lib/main.dart
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:goviya_app/startup.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:goviya_app/util/connectivity_utils.dart';
import 'firebase_options.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:goviya_app/l10n/app_localizations.dart';
import 'notification_service.dart';
// ADD THIS IMPORT


@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  print('Handling a background message: ${message.messageId}');
  print('Background message: ${message.notification?.title}');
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

  // ADD INTERNET CONNECTIVITY CHECK HERE
  final isConnected = await ConnectivityUtils.isConnected();
  if (!isConnected) {
    // If no internet, show a dialog and don't run the app immediately
    runApp(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: NoInternetScreen(), // A new screen to show the dialog
      ),
    );
  } else {
    // If internet is connected, proceed to run the main app
    runApp(const GoviyaApp());
  }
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

// NEW WIDGET TO DISPLAY NO INTERNET DIALOG
class NoInternetScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // We use Future.delayed to ensure the dialog is shown after the widget tree is built
    // This avoids the "setState() or markNeedsBuild() called during build" error
    Future.delayed(Duration.zero, () => _showNoInternetDialog(context));
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.wifi_off, size: 100, color: Colors.grey),
            SizedBox(height: 20),
            Text(
              'No Internet Connection',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            Text('Please check your network settings.'),
          ],
        ),
      ),
    );
  }

  void _showNoInternetDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false, // User must tap button to dismiss
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text("No Internet Connection"),
          content: Text("Please turn on your Wi-Fi or mobile data to use the app."),
          actions: <Widget>[
            TextButton(
              child: Text("Retry"),
              onPressed: () async {
                Navigator.of(dialogContext).pop(); // Dismiss the current dialog
                // Re-check internet connection
                final isConnected = await ConnectivityUtils.isConnected();
                if (isConnected) {
                  // If connected, navigate to the main app
                  runApp(const GoviyaApp());
                } else {
                  // If still not connected, show the dialog again
                  _showNoInternetDialog(context);
                }
              },
            ),
            TextButton(
              child: Text("Exit"),
              onPressed: () {
                // In a real app, you might want to exit the app
                // For demonstration, we'll just pop the dialog
                Navigator.of(dialogContext).pop();
              },
            ),
          ],
        );
      },
    );
  }
}