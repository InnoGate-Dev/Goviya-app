import 'package:flutter/material.dart';
import '../firebase/firestore_service.dart';
import '../models/user.dart';
import '../util/bankdetail.dart';

class BankDataScreen extends StatefulWidget {
  final String uid;
  const BankDataScreen({super.key, required this.uid});

  @override
  State<BankDataScreen> createState() => _BankDataScreen();
}

class _BankDataScreen extends State<BankDataScreen> {
  // Form controllers
  final _formKey = GlobalKey<FormState>();
  final _firestoreService = FirestoreService();
  final _bankDetailService = ManageBankDetails();
  // Text editing controllers
  late TextEditingController _bankNameController;
  late TextEditingController _accountNumberController;
  late TextEditingController _accountHolderNameController;
  late TextEditingController _branchController;

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    initializeControllers();
    loadUserData();
  }

  void initializeControllers() {
    _bankNameController = TextEditingController();
    _accountNumberController = TextEditingController();
    _accountHolderNameController = TextEditingController();
    _branchController = TextEditingController();
  }

  Future<void> loadUserData() async {
    try {
      UserModel? user = await _firestoreService.getUser(widget.uid);
      if (user != null && mounted) {
        setState(() {
          _bankNameController.text = user.bankName ?? '';
          _accountNumberController.text = user.accountNumber ?? '';
          _accountHolderNameController.text = user.accountHolderName ?? '';
          _branchController.text = user.branch ?? '';
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading bank details: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate()) {
      try {
        // Create a map of bank details to update
        final bankDetails = {
          'bankName': _bankNameController.text.trim(),
          'accountNumber': _accountNumberController.text.trim(),
          'accountHolderName': _accountHolderNameController.text.trim(),
          'branch': _branchController.text.trim(),
        };

        // Update bank details in Firestore
        await _bankDetailService.updateUserBankDetails(widget.uid, bankDetails);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Bank details updated successfully')),
          );
          Navigator.pop(context);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error updating bank details: $e')),
          );
        }
      }
    }
  }

  @override
  void dispose() {
    // Dispose all controllers to prevent memory leaks
    _bankNameController.dispose();
    _accountNumberController.dispose();
    _accountHolderNameController.dispose();
    _branchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: const Text(
            'Bank Details',
            style: TextStyle(
              color: Colors.black,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        body: const Center(
          child: CircularProgressIndicator(
            color: Color(0xFF5C8D69),
          ),
        ),
      );
    }

    return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: const Text(
            'Bank Details',
            style: TextStyle(
              color: Colors.black,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        body: SafeArea(
        child: SingleChildScrollView(
        child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),