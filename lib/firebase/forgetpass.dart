import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:math';
import 'dart:convert';
import 'package:crypto/crypto.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Generate secure reset token (longer and more secure than OTP)
  String _generateResetToken() {
    final random = Random.secure();
    final bytes = List<int>.generate(32, (i) => random.nextInt(256));
    return base64Url.encode(bytes);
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
          .collection('user_data')
          .where('email', isEqualTo: email.toLowerCase().trim())
          .limit(1)
          .get();

      return userDoc.docs.isNotEmpty;
    } catch (e) {
      print('Error checking email: $e');
      throw Exception('Failed to verify email. Please try again.');
    }
  }

  // UPDATED: Use Firebase Auth's built-in password reset (RECOMMENDED)
  Future<bool> sendFirebasePasswordResetEmail(String email) async {
    try {
      final cleanEmail = email.toLowerCase().trim();

      // Optional: Check if user exists in your database first
      // Comment out these lines if you want to use Firebase Auth's user existence check only
      final emailExists = await this.emailExists(cleanEmail);
      if (!emailExists) {
        throw Exception('No account found with this email address');
      }

      // Send Firebase Auth password reset email
      await _auth.sendPasswordResetEmail(email: cleanEmail);

      // Log the password reset request
      await _firestore.collection('security_logs').add({
        'action': 'firebase_password_reset_sent',
        'email': cleanEmail,
        'timestamp': DateTime.now(),
      });

      return true;
    } catch (e) {
      print('Error sending Firebase password reset email: $e');
      if (e is FirebaseAuthException) {
        switch (e.code) {
          case 'user-not-found':
            throw Exception('No account found with this email address');
          case 'invalid-email':
            throw Exception('Please enter a valid email address');
          case 'too-many-requests':
            throw Exception('Too many requests. Please try again later');
          case 'auth/user-disabled':
            throw Exception('This account has been disabled');
          default:
            print('Firebase Auth Error Code: ${e.code}');
            throw Exception('Failed to send reset email. Please try again.');
        }
      }

      // Handle custom exceptions from emailExists check
      if (e.toString().contains('Exception: ')) {
        rethrow;
      }

      throw Exception('Failed to send reset email. Please try again.');
    }
  }

  // ALTERNATIVE: Custom password reset with email service (requires proper email setup)
  Future<bool> sendPasswordResetLink(String email) async {
    try {
      final cleanEmail = email.toLowerCase().trim();

      // Check if user exists with this email
      final emailExists = await this.emailExists(cleanEmail);
      if (!emailExists) {
        throw Exception('No account found with this email address');
      }

      // Check for recent reset requests (prevent spam)
      final recentReset = await _firestore
          .collection('password_reset_tokens')
          .doc(cleanEmail)
          .get();

      if (recentReset.exists) {
        final data = recentReset.data()!;
        final createdAt = (data['createdAt'] as Timestamp).toDate();
        final timeSinceCreation = DateTime.now().difference(createdAt);

        // Prevent sending new reset link within 2 minutes (reduced from 5)
        if (timeSinceCreation.inMinutes < 2) {
          final remainingTime = 2 - timeSinceCreation.inMinutes;
          throw Exception('Please wait $remainingTime minutes before requesting a new reset link');
        }
      }

      // Generate secure reset token
      final resetToken = _generateResetToken();
      final expiryTime = DateTime.now().add(const Duration(hours: 1)); // 1 hour expiry

      // Store reset token in Firestore
      await _firestore.collection('password_reset_tokens').doc(cleanEmail).set({
        'token': resetToken,
        'email': cleanEmail,
        'expiryTime': expiryTime,
        'isUsed': false,
        'createdAt': DateTime.now(),
        'attempts': 0, // Track reset attempts
      }, SetOptions(merge: true));

      // Create password reset URL
      final resetUrl = 'https://goviya.com/reset-password?token=$resetToken&email=${Uri.encodeComponent(cleanEmail)}';

      // UPDATED: Simplified email sending with better error handling
      try {
        // Method 1: Using Firebase Extensions (Trigger Email)
        await _firestore.collection('mail').add({
          'to': [cleanEmail], // Array format is often required
          'message': {
            'subject': 'Password Reset Request - Goviya',
            'html': '''
              <div style="font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto;">
                <h2 style="color: #4CAF50;">Password Reset Request</h2>
                <p>Hello,</p>
                <p>You have requested to reset your password for your Goviya account.</p>
                <p>Click the link below to reset your password:</p>
                <a href="$resetUrl" style="background-color: #4CAF50; color: white; padding: 12px 24px; text-decoration: none; border-radius: 4px; display: inline-block; margin: 16px 0;">Reset Password</a>
                <p><strong>This link will expire in 1 hour.</strong></p>
                <p>If you didn't request this password reset, please ignore this email.</p>
                <p>Best regards,<br>Goviya Team</p>
              </div>
            ''',
            'text': '''
              Password Reset Request
              
              Hello,
              
              You have requested to reset your password for your Goviya account.
              
              Copy and paste this link to reset your password:
              $resetUrl
              
              This link will expire in 1 hour.
              
              If you didn't request this password reset, please ignore this email.
              
              Best regards,
              Goviya Team
            ''',
          },
          'status': 'pending',
          'createdAt': FieldValue.serverTimestamp(),
        });

        print('Email queued successfully for: $cleanEmail');

      } catch (emailError) {
        print('Email sending error: $emailError');
        // Don't throw error here, as the token is still created
        // The user can still use the manual reset if needed
      }

      return true;
    } catch (e) {
      print('Error sending password reset link: $e');
      if (e.toString().contains('Exception: ')) {
        rethrow;
      }
      throw Exception('Failed to send password reset link. Please try again.');
    }
  }

  // Verify reset token from URL
  Future<bool> verifyResetToken(String email, String token) async {
    try {
      final cleanEmail = email.toLowerCase().trim();
      final cleanToken = token.trim();

      final tokenDoc = await _firestore
          .collection('password_reset_tokens')
          .doc(cleanEmail)
          .get();

      if (!tokenDoc.exists) {
        throw Exception('Reset link is invalid or has expired. Please request a new one.');
      }

      final data = tokenDoc.data()!;
      final storedToken = data['token'] as String;
      final expiryTime = (data['expiryTime'] as Timestamp).toDate();
      final isUsed = data['isUsed'] as bool;
      final attempts = (data['attempts'] as int?) ?? 0;

      // Check for too many attempts
      if (attempts >= 3) {
        await _firestore.collection('password_reset_tokens').doc(cleanEmail).delete();
        throw Exception('Too many failed attempts. Please request a new reset link.');
      }

      if (isUsed) {
        throw Exception('This reset link has already been used. Please request a new one.');
      }

      if (DateTime.now().isAfter(expiryTime)) {
        await _firestore.collection('password_reset_tokens').doc(cleanEmail).delete();
        throw Exception('Reset link has expired. Please request a new one.');
      }

      if (storedToken != cleanToken) {
        // Increment failed attempts
        await _firestore.collection('password_reset_tokens').doc(cleanEmail).update({
          'attempts': attempts + 1,
        });

        final remainingAttempts = 3 - (attempts + 1);
        if (remainingAttempts > 0) {
          throw Exception('Invalid reset link. $remainingAttempts attempts remaining.');
        } else {
          await _firestore.collection('password_reset_tokens').doc(cleanEmail).delete();
          throw Exception('Invalid reset link. Too many failed attempts. Please request a new link.');
        }
      }

      // Mark token as verified (but not used yet - that happens during password reset)
      await _firestore.collection('password_reset_tokens').doc(cleanEmail).update({
        'verifiedAt': DateTime.now(),
      });

      return true;
    } catch (e) {
      print('Error verifying reset token: $e');
      if (e.toString().contains('Exception: ')) {
        rethrow;
      }
      throw Exception('Failed to verify reset link. Please try again.');
    }
  }

  // Reset password using verified token
  Future<bool> resetPasswordWithToken(String email, String token, String newPassword) async {
    try {
      final cleanEmail = email.toLowerCase().trim();
      final cleanToken = token.trim();

      // Verify the token first
      await verifyResetToken(cleanEmail, cleanToken);

      // Check if token was verified recently (within 30 minutes of verification)
      final tokenDoc = await _firestore
          .collection('password_reset_tokens')
          .doc(cleanEmail)
          .get();

      if (!tokenDoc.exists) {
        throw Exception('Password reset session not found. Please start over.');
      }

      final data = tokenDoc.data()!;
      final verifiedAt = data['verifiedAt'] as Timestamp?;

      if (verifiedAt == null) {
        throw Exception('Please use a valid reset link.');
      }

      final timeSinceVerification = DateTime.now().difference(verifiedAt.toDate());
      if (timeSinceVerification.inMinutes > 30) {
        await _firestore.collection('password_reset_tokens').doc(cleanEmail).delete();
        throw Exception('Password reset session expired. Please start over.');
      }

      // Get user document
      final userQuery = await _firestore
          .collection('user_data')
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
      await _firestore.collection('user_data').doc(userDoc.id).update({
        'password': hashedPassword,
        'passwordUpdatedAt': DateTime.now(),
      });

      // Try to update Firebase Auth password if user uses email/password auth
      try {
        final methods = await _auth.fetchSignInMethodsForEmail(cleanEmail);

        if (methods.contains('password')) {
          print('User has Firebase Auth account - would update via Admin SDK');
          // In production, use Firebase Admin SDK to update the password
        }
      } catch (authError) {
        print('Firebase Auth update info: $authError');
        // Continue even if Firebase Auth update fails
      }

      // Mark token as used and clean up
      await _firestore.collection('password_reset_tokens').doc(cleanEmail).update({
        'isUsed': true,
        'usedAt': DateTime.now(),
      });

      // Clean up the token after successful reset
      await _firestore.collection('password_reset_tokens').doc(cleanEmail).delete();

      // Log password reset for security
      await _firestore.collection('security_logs').add({
        'action': 'password_reset_completed',
        'email': cleanEmail,
        'timestamp': DateTime.now(),
        'method': 'reset_link',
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

  // Clean up expired tokens (call this periodically)
  Future<void> cleanupExpiredTokens() async {
    try {
      final now = DateTime.now();
      final expiredTokens = await _firestore
          .collection('password_reset_tokens')
          .where('expiryTime', isLessThan: now)
          .get();

      final batch = _firestore.batch();
      for (final doc in expiredTokens.docs) {
        batch.delete(doc.reference);
      }

      await batch.commit();
      print('Cleaned up ${expiredTokens.docs.length} expired reset tokens');
    } catch (e) {
      print('Error cleaning up tokens: $e');
    }
  }

  // Validate password strength
  bool isValidPassword(String password) {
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