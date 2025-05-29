import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../firebase/firestore_service.dart';
//import '../services/firestore_service.dart'; // Import your FirestoreService

class DeleteAccountScreen extends StatefulWidget {
  const DeleteAccountScreen({Key? key}) : super(key: key);

  @override
  State<DeleteAccountScreen> createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends State<DeleteAccountScreen>
    with TickerProviderStateMixin {
  final TextEditingController _confirmController = TextEditingController();
  final TextEditingController _reasonController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isPasswordVisible = false;
  bool _hasAcceptedTerms = false;
  bool _isLoading = false;
  String _selectedReason = '';

  late AnimationController _warningAnimationController;
  late Animation<double> _warningAnimation;

  // Firebase services
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirestoreService _firestoreService = FirestoreService();

  final List<String> _deletionReasons = [
    'I no longer need this service',
    'Privacy concerns',
    'Too many notifications',
    'Found a better alternative',
    'Technical issues',
    'Account security concerns',
    'Other'
  ];

  @override
  void initState() {
    super.initState();
    _warningAnimationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _warningAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _warningAnimationController,
      curve: Curves.easeInOut,
    ));
    _warningAnimationController.forward();
  }

  @override
  void dispose() {
    _confirmController.dispose();
    _reasonController.dispose();
    _passwordController.dispose();
    _warningAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Delete Account',
          style: TextStyle(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Warning Section
            FadeTransition(
              opacity: _warningAnimation,
              child: _buildWarningSection(),
            ),

            const SizedBox(height: 32),

            // What happens section
            _buildWhatHappensSection(),

            const SizedBox(height: 32),

            // Reason for deletion
            _buildReasonSection(),

            const SizedBox(height: 32),

            // Password confirmation
            _buildPasswordSection(),

            const SizedBox(height: 32),

            // Type DELETE confirmation
            _buildConfirmationSection(),

            const SizedBox(height: 32),

            // Terms checkbox
            _buildTermsSection(),

            const SizedBox(height: 40),

            // Delete button
            _buildDeleteButton(),

            const SizedBox(height: 20),

            // Alternative option
          ],
        ),
      ),
    );
  }

  Widget _buildWarningSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.red[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.red[200]!),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.red[100],
              borderRadius: BorderRadius.circular(24),
            ),
            child: Icon(
              Icons.warning_rounded,
              color: Colors.red[600],
              size: 32,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Account Deletion Warning',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.red[700],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWhatHappensSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.info_outline,
                color: Colors.blue[600],
                size: 24,
              ),
              const SizedBox(width: 12),
              Text(
                'What happens when \n you delete your account?',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[800],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _buildTimelineItem(
            'Account deactivated and hidden from other users',
            Colors.orange,
          ),
          _buildTimelineItem(
            'Complete permanent deletion of all data',
            Colors.red,
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineItem(String description, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 2),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey[600],
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReasonSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Why are you deleting your account?',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.grey[800],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'This helps us improve our service (optional)',
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey[600],
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _deletionReasons.map((reason) {
            final isSelected = _selectedReason == reason;
            return InkWell(
              onTap: () {
                setState(() {
                  _selectedReason = isSelected ? '' : reason;
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected ? Colors.blue[100] : Colors.grey[100],
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected ? Colors.blue[300]! : Colors.grey[300]!,
                  ),
                ),
                child: Text(
                  reason,
                  style: TextStyle(
                    fontSize: 14,
                    color: isSelected ? Colors.blue[700] : Colors.grey[700],
                    fontWeight: isSelected ? FontWeight.w500 : FontWeight.normal,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        if (_selectedReason == 'Other') ...[
          const SizedBox(height: 16),
          TextField(
            controller: _reasonController,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: 'Please tell us more...',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: Colors.blue[400]!),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildPasswordSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Confirm your password',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.grey[800],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Enter your current password to continue',
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey[600],
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _passwordController,
          obscureText: !_isPasswordVisible,
          decoration: InputDecoration(
            hintText: 'Enter your password',
            prefixIcon: const Icon(Icons.lock_outline),
            suffixIcon: IconButton(
              icon: Icon(
                _isPasswordVisible ? Icons.visibility : Icons.visibility_off,
              ),
              onPressed: () {
                setState(() {
                  _isPasswordVisible = !_isPasswordVisible;
                });
              },
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.blue[400]!),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildConfirmationSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Type "DELETE" to confirm',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.grey[800],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'This confirms that you understand the consequences',
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey[600],
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _confirmController,
          decoration: InputDecoration(
            hintText: 'Type DELETE here',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.red[400]!),
            ),
          ),
          onChanged: (value) {
            setState(() {});
          },
        ),
      ],
    );
  }

  Widget _buildTermsSection() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Checkbox(
          value: _hasAcceptedTerms,
          onChanged: (value) {
            setState(() {
              _hasAcceptedTerms = value ?? false;
            });
          },
          activeColor: Colors.red[600],
        ),
        Expanded(
          child: GestureDetector(
            onTap: () {
              setState(() {
                _hasAcceptedTerms = !_hasAcceptedTerms;
              });
            },
            child: Padding(
              padding: const EdgeInsets.only(top: 12),
              child: RichText(
                text: TextSpan(
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[700],
                    height: 1.4,
                  ),
                  children: [
                    const TextSpan(
                      text: 'I understand that my account will be permanently deleted after 30 days and this action cannot be undone. I have read and agree to the ',
                    ),
                    TextSpan(
                      text: 'deletion policy',
                      style: TextStyle(
                        color: Colors.blue[600],
                        decoration: TextDecoration.underline,
                      ),
                    ),
                    const TextSpan(text: '.'),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDeleteButton() {
    final isEnabled = _confirmController.text.toUpperCase() == 'DELETE' &&
        _passwordController.text.isNotEmpty &&
        _hasAcceptedTerms;

    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        onPressed: isEnabled && !_isLoading ? _handleDeleteAccount : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.red[600],
          disabledBackgroundColor: Colors.grey[300],
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        child: _isLoading
            ? const SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
          ),
        )
            : const Text(
          'Delete My Account',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  void _handleDeleteAccount() async {
    // Show final confirmation dialog
    final confirmed = await _showFinalConfirmationDialog();
    if (!confirmed) return;

    setState(() {
      _isLoading = true;
    });

    try {
      // Get current user
      User? currentUser = _auth.currentUser;
      if (currentUser == null) {
        _showErrorDialog('No user logged in');
        return;
      }

      // Verify password by re-authenticating
      AuthCredential credential = EmailAuthProvider.credential(
        email: currentUser.email!,
        password: _passwordController.text.trim(),
      );

      await currentUser.reauthenticateWithCredential(credential);

      // Deactivate account by setting is_active to false
      await _deactivateUserAccount(currentUser.uid);

      // Log deletion reason if provided
      await _logDeletionReason(currentUser.uid);

      // Show success dialog
      _showSuccessDialog();

    } on FirebaseAuthException catch (e) {
      String errorMessage = 'Authentication failed';
      if (e.code == 'wrong-password') {
        errorMessage = 'Incorrect password. Please try again.';
      } else if (e.code == 'too-many-requests') {
        errorMessage = 'Too many failed attempts. Please try again later.';
      }
      _showErrorDialog(errorMessage);
    } catch (e) {
      _showErrorDialog('Failed to delete account. Please try again.');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _deactivateUserAccount(String uid) async {
    try {
      // Update user document to set is_active to false
      await FirebaseFirestore.instance
          .collection('user_data')
          .doc(uid)
          .update({
        'is_active': false,
        'deactivated_at': FieldValue.serverTimestamp(),
        'deletion_scheduled_for': DateTime.now().add(const Duration(days: 30)),
      });

      // You can also update other related data here
      // For example, deactivate harvest notifications
      await _deactivateHarvestNotifications(uid);

    } catch (e) {
      print('Error deactivating user account: $e');
      throw Exception('Failed to deactivate account');
    }
  }

  Future<void> _deactivateHarvestNotifications(String uid) async {
    try {
      // Get all harvest notifications for this user
      QuerySnapshot notifications = await FirebaseFirestore.instance
          .collection('harvest_notification')
          .where('farmer_id', isEqualTo: uid)
          .get();

      // Update each notification to set isActive to 'false'
      WriteBatch batch = FirebaseFirestore.instance.batch();
      for (QueryDocumentSnapshot doc in notifications.docs) {
        batch.update(doc.reference, {'isActive': 'false'});
      }
      await batch.commit();

    } catch (e) {
      print('Error deactivating harvest notifications: $e');
      // Don't throw error here as it's not critical
    }
  }

  Future<void> _logDeletionReason(String uid) async {
    if (_selectedReason.isEmpty) return;

    try {
      String reason = _selectedReason;
      if (_selectedReason == 'Other' && _reasonController.text.isNotEmpty) {
        reason = _reasonController.text.trim();
      }

      await FirebaseFirestore.instance
          .collection('deletion_logs')
          .add({
        'user_id': uid,
        'reason': reason,
        'deleted_at': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error logging deletion reason: $e');
      // Don't throw error as this is not critical
    }
  }

  Future<bool> _showFinalConfirmationDialog() async {
    return await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        title: Row(
          children: [
            Icon(Icons.warning, color: Colors.red[600]),
            const SizedBox(width: 12),
            const Text('Final Confirmation'),
          ],
        ),
        content: const Text(
          'Are you absolutely sure you want to delete your account?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red[600],
            ),
            child: const Text(
              'Yes, Delete',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    ) ?? false;
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.orange[100],
                borderRadius: BorderRadius.circular(32),
              ),
              child: Icon(
                Icons.schedule,
                color: Colors.orange[600],
                size: 32,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Account Deletion Scheduled',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              'Your account has been deactivated and will be permanently deleted in 30 days. You can reactivate it anytime before then by logging in.',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.of(context).pop(); // Go back to previous screen
                // Optionally sign out the user
                _auth.signOut();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange[600],
              ),
              child: const Text(
                'Understood',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showErrorDialog([String? message]) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        title: Row(
          children: [
            Icon(Icons.error, color: Colors.red[600]),
            const SizedBox(width: 12),
            const Text('Error'),
          ],
        ),
        content: Text(
          message ?? 'Failed to delete account. Please check your password and try again.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}