import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<UserCredential?> signInWithGoogle() async {
    try {
      // Trigger Google Sign-In flow
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

      if (googleUser == null) return null;

      // Obtain auth details
      final GoogleSignInAuthentication googleAuth =
      await googleUser.authentication;

      // Create credential
      final OAuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Sign in to Firebase with Google credentials
      return await _auth.signInWithCredential(credential);
    } catch (e) {
      print('Error signing in with Google: $e');
      return null;
    }
  }

  Future<Map<String, dynamic>?> signUpWithGoogle() async {
    try {
      // Trigger Google Sign-In flow
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

      if (googleUser == null) return null;

      // Obtain auth details
      final GoogleSignInAuthentication googleAuth =
      await googleUser.authentication;

      // Create credential
      final OAuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Sign in to Firebase with Google credentials
      final UserCredential userCredential = await _auth.signInWithCredential(credential);

      if (userCredential.user != null) {
        // Check if user already exists in Firestore
        final DocumentSnapshot userDoc = await _firestore
            .collection("user_data")
            .doc(userCredential.user!.uid)
            .get();

        if (userDoc.exists) {
          // User already exists, return existing user data
          return {
            'userCredential': userCredential,
            'isNewUser': false,
            'existingData': userDoc.data() as Map<String, dynamic>
          };
        } else {
          // New user, return credential and Google user info for additional data collection
          return {
            'userCredential': userCredential,
            'isNewUser': true,
            'googleUser': googleUser
          };
        }
      }

      return null;
    } catch (e) {
      print('Error signing up with Google: $e');
      return null;
    }
  }

  Future<bool> saveGoogleUserData({
    required UserCredential userCredential,
    required GoogleSignInAccount googleUser,
    String? dob,
    String? nic,
    String? contactNumber,
    String? address,
    String? province,
    String? district,
    Map<String, double>? location,
  }) async {
    try {
      await _firestore.collection("user_data").doc(userCredential.user!.uid).set({
        "uid": userCredential.user!.uid,
        "name": googleUser.displayName ?? '',
        "email": googleUser.email,
        "dob": dob ?? '',
        "nic": nic ?? '',
        "contact_number": contactNumber ?? '',
        "address": address ?? '',
        "province": province ?? '',
        "district": district ?? '',
        "location": location,
        "profile_photo": googleUser.photoUrl ?? '',
        "auth_provider": "google",
        "created_at": FieldValue.serverTimestamp(),
        "updated_at": FieldValue.serverTimestamp(),
        "is_active": true,
      });
      return true;
    } catch (e) {
      print('Error saving Google user data: $e');
      return false;
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
    await _googleSignIn.signOut();
  }
}