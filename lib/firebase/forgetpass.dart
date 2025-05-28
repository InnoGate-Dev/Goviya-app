import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:math';
import 'dart:convert';
import 'package:crypto/crypto.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Generate 5-digit OTP
  String _generateOTP() {
    final random = Random();
    return (10000 + random.nextInt(90000)).toString();
  }

  // Hash password (use this for storing passwords securely)
  String _hashPassword(String password) {
    var bytes = utf8.encode(password);
    var digest = sha256.convert(bytes);
    return digest.toString();
  }

  // Check if email exists in your user database
  Future<bool> emailExists(String email) async {
    try {
      final userDoc = await _firestore
          .collection('users')
          .where('email', isEqualTo: email.toLowerCase().trim())
          .limit(1)
          .get();

      return userDoc.docs.isNotEmpty;
    } catch (e) {
      print('Error checking email: $e');
      throw Exception('Failed to verify email. Please try again.');
    }
  }

  // Send OTP to email
  Future<bool> sendOTPToEmail(String email) async {
    try {
      final cleanEmail = email.toLowerCase().trim();

      // Check if user exists with this email
      final emailExists = await this.emailExists(cleanEmail);
      if (!emailExists) {
        throw Exception('No account found with this email address');
      }

      // Check for recent OTP requests (prevent spam)
      final recentOTP = await _firestore
          .collection('password_reset_otps')
          .doc(cleanEmail)
          .get();

      if (recentOTP.exists) {
        final data = recentOTP.data()!;
        final createdAt = (data['createdAt'] as Timestamp).toDate();
        final timeSinceCreation = DateTime.now().difference(createdAt);

        // Prevent sending new OTP within 60 seconds
        if (timeSinceCreation.inSeconds < 60) {
          throw Exception('Please wait ${60 - timeSinceCreation.inSeconds} seconds before requesting a new OTP');
        }
      }

      // Generate OTP
      final otp = _generateOTP();
      final expiryTime = DateTime.now().add(const Duration(minutes: 10));

      // Store OTP in Firestore
      await _firestore.collection('password_reset_otps').doc(cleanEmail).set({
        'otp': otp,
        'email': cleanEmail,
        'expiryTime': expiryTime,
        'isUsed': false,
        'createdAt': DateTime.now(),
        'attempts': 0, // Track verification attempts
      }, SetOptions(merge: true));

      // Send email using Firebase Functions
      await _firestore.collection('mail').add({
        'to': cleanEmail,
        'template': {
          'name': 'password-reset-otp',
          'data': {
            'otp': otp,
            'email': cleanEmail,
          },
        },
        'status': 'pending',
        'createdAt': DateTime.now(),
      });

      return true;
    } catch (e) {
      print('Error sending OTP: $e');
      if (e.toString().contains('Exception: ')) {
        rethrow;
      }
      throw Exception('Failed to send OTP. Please try again.');
    }
  }

  // Verify OTP
  Future<bool> verifyOTP(String email, String otp) async {
    try {
      final cleanEmail = email.toLowerCase().trim();
      final cleanOTP = otp.trim();

      final otpDoc = await _firestore
          .collection('password_reset_otps')
          .doc(cleanEmail)
          .get();

      if (!otpDoc.exists) {
        throw Exception('OTP session not found. Please request a new OTP.');
      }

      final data = otpDoc.data()!;
      final storedOTP = data['otp'] as String;
      final expiryTime = (data['expiryTime'] as Timestamp).toDate();
      final isUsed = data['isUsed'] as bool;
      final attempts = (data['attempts'] as int?) ?? 0;

      // Check for too many attempts
      if (attempts >= 5) {
        await _firestore.collection('password_reset_otps').doc(cleanEmail).delete();
        throw Exception('Too many failed attempts. Please request a new OTP.');
      }

      if (isUsed) {
        throw Exception('This OTP has already been used. Please request a new one.');
      }

      if (DateTime.now().isAfter(expiryTime)) {
        await _firestore.collection('password_reset_otps').doc(cleanEmail).delete();
        throw Exception('OTP has expired. Please request a new one.');
      }

      if (storedOTP != cleanOTP) {
        // Increment failed attempts
        await _firestore.collection('password_reset_otps').doc(cleanEmail).update({
          'attempts': attempts + 1,
        });

        final remainingAttempts = 5 - (attempts + 1);
        if (remainingAttempts > 0) {
          throw Exception('Invalid OTP. $remainingAttempts attempts remaining.');
        } else {
          await _firestore.collection('password_reset_otps').doc(cleanEmail).delete();
          throw Exception('Invalid OTP. Too many failed attempts. Please request a new OTP.');
        }
      }

      // Mark OTP as used
      await _firestore.collection('password_reset_otps').doc(cleanEmail).update({
        'isUsed': true,
        'verifiedAt': DateTime.now(),
      });

      return true;
    } catch (e) {
      print('Error verifying OTP: $e');
      if (e.toString().contains('Exception: ')) {
        rethrow;
      }
      throw Exception('Failed to verify OTP. Please try again.');
    }
  }

  // Reset password
  Future<bool> resetPassword(String email, String newPassword) async {
    try {
      final cleanEmail = email.toLowerCase().trim();

      // Check if OTP was verified for this email recently (within 30 minutes)
      final otpDoc = await _firestore
          .collection('password_reset_otps')
          .doc(cleanEmail)
          .get();

      if (!otpDoc.exists) {
        throw Exception('Password reset session not found. Please start over.');
      }

      final data = otpDoc.data()!;
      final isUsed = data['isUsed'] as bool;
      final verifiedAt = data['verifiedAt'] as Timestamp?;

      if (!isUsed || verifiedAt == null) {
        throw Exception('Please verify your OTP first.');
      }

      final timeSinceVerification = DateTime.now().difference(verifiedAt.toDate());
      if (timeSinceVerification.inMinutes > 30) {
        await _firestore.collection('password_reset_otps').doc(cleanEmail).delete();
        throw Exception('Password reset session expired. Please start over.');
      }

      // Get user document
      final userQuery = await _firestore
          .collection('users')
          .where('email', isEqualTo: cleanEmail)
          .limit(1)
          .get();

      if (userQuery.docs.isEmpty) {
        throw Exception('User account not found.');
      }

      final userDoc = userQuery.docs.first;

      // Hash the new password
      final hashedPassword = _hashPassword(newPassword);

      // Update password in Firestore
      await _firestore.collection('users').doc(userDoc.id).update({
        'password': hashedPassword,
        'passwordUpdatedAt': DateTime.now(),
      });

      // Try to update Firebase Auth password if user uses email/password auth
      try {
        // First, check if user exists in Firebase Auth
        final methods = await _auth.fetchSignInMethodsForEmail(cleanEmail);

        if (methods.contains('password')) {
          // If user has email/password auth, we need to use admin SDK
          // For now, we'll log this - in production, use Firebase Admin SDK
          print('User has Firebase Auth account - would update via Admin SDK');

          // Alternative: Send password reset email from Firebase Auth
          // await _auth.sendPasswordResetEmail(email: cleanEmail);
        }
      } catch (authError) {
        print('Firebase Auth update info: $authError');
        // Continue even if Firebase Auth update fails
      }

      // Clean up OTP document
      await _firestore.collection('password_reset_otps').doc(cleanEmail).delete();

      // Log password reset for security
      await _firestore.collection('security_logs').add({
        'action': 'password_reset',
        'email': cleanEmail,
        'timestamp': DateTime.now(),
        'ip': 'client_ip', // You'd get this from your backend
      });

      return true;
    } catch (e) {
      print('Error resetting password: $e');
      if (e.toString().contains('Exception: ')) {
        rethrow;
      }
      throw Exception('Failed to reset password. Please try again.');
    }
  }

  // Clean up expired OTPs (call this periodically)
  Future<void> cleanupExpiredOTPs() async {
    try {
      final now = DateTime.now();
      final expiredOTPs = await _firestore
          .collection('password_reset_otps')
          .where('expiryTime', isLessThan: now)
          .get();

      final batch = _firestore.batch();
      for (final doc in expiredOTPs.docs) {
        batch.delete(doc.reference);
      }

      await batch.commit();
      print('Cleaned up ${expiredOTPs.docs.length} expired OTPs');
    } catch (e) {
      print('Error cleaning up OTPs: $e');
    }
  }

  // Validate password strength
  bool isValidPassword(String password) {
    // At least 8 characters, contains uppercase, lowercase, number, and special character
    return password.length >= 8 &&
        RegExp(r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[@$!%*?&])[A-Za-z\d@$!%*?&]').hasMatch(password);
  }

  // Get password strength message
  String getPasswordStrengthMessage(String password) {
    if (password.length < 8) {
      return 'Password must be at least 8 characters';
    }
    if (!RegExp(r'(?=.*[a-z])').hasMatch(password)) {
      return 'Password must contain lowercase letters';
    }
    if (!RegExp(r'(?=.*[A-Z])').hasMatch(password)) {
      return 'Password must contain uppercase letters';
    }
    if (!RegExp(r'(?=.*\d)').hasMatch(password)) {
      return 'Password must contain numbers';
    }
    if (!RegExp(r'(?=.*[@$!%*?&])').hasMatch(password)) {
      return 'Password must contain special characters (@\$!%*?&)';
    }
    return 'Password is strong';
  }
}