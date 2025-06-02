import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:goviya_app/home/home.dart';
import 'package:goviya_app/startup.dart';
import 'package:goviya_app/firebase/firestore_service.dart';
import 'package:goviya_app/notification_service.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({Key? key}) : super(key: key);

  Future<bool> _checkUserStatus(String uid) async {
    final firestoreService = FirestoreService();
    return await firestoreService.CheckIsUserActive(uid);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          // Show a loading indicator while checking auth state
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasData && snapshot.data != null) {
          // User is signed in, check if account is active
          return FutureBuilder<bool>(
            future: _checkUserStatus(snapshot.data!.uid),
            builder: (context, statusSnapshot) {
              if (statusSnapshot.connectionState == ConnectionState.waiting) {
                return const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              }

              if (statusSnapshot.hasData && statusSnapshot.data == true) {
                // User is active, show HomePage
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  NotificationService.showLocalNotification(
                    title: 'Hello, Welcome back!',
                    body: 'Goviya Modern solution to help farmers!',
                  );
                });
                return const HomePage();
              } else {
                // User account is deactivated or error occurred, sign out
                FirebaseAuth.instance.signOut();
                return const Startup();
              }
            },
          );
        } else {
          // No user signed in, show Startup screen
          return const Startup();
        }
      },
    );
  }
}