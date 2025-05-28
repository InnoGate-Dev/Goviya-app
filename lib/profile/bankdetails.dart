import 'package:flutter/material.dart';
// Adjust these import paths as per your project structure
import '../models/bankdataModel.dart';
import '../util/bankdetail.dart';   // Assuming BankDataModel is in 'models'

class BankDataScreen extends StatefulWidget {
  final String uid; // User ID, likely also the farmer_Id or related to it
  const BankDataScreen({super.key, required this.uid});

  @override
  State<BankDataScreen> createState() => _BankDataScreenState();
}

class _BankDataScreenState extends State<BankDataScreen> {
  final _formKey = GlobalKey<FormState>();
  final _bankDetailService = ManageBankDetails();

  late TextEditingController _bankNameController;
  late TextEditingController _accountNumberController;
  late TextEditingController _accountHolderNameController;
  late TextEditingController _branchController;
  // To store farmer_Id, assuming it's loaded and needs to be re-saved
  String? _farmerId;

  bool isLoading = true;
  bool _isSaving = false;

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
    if (!mounted) return;
    setState(() => isLoading = true);
    try {
      // Pass uid to loadUserBankData
      BankDataModel? bankData = await _bankDetailService.loadUserBankData(widget.uid, context);
      if (bankData != null && mounted) {
        setState(() {
          _bankNameController.text = bankData.bankname;
          _accountNumberController.text = bankData.bankAccountNumber;
          _accountHolderNameController.text = bankData.accountHolder;
          _branchController.text = bankData.bankBranch;
          _farmerId = bankData.farmer_Id; // Store farmer_Id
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
      if (!mounted) return;
      setState(() => _isSaving = true);

      try {
        // Create a BankDataModel instance with current form values and loaded farmer_Id
        final bankDataToSave = BankDataModel(
          bankname: _bankNameController.text.trim(),
          bankAccountNumber: _accountNumberController.text.trim(),
          accountHolder: _accountHolderNameController.text.trim(),
          bankBranch: _branchController.text.trim(),

          farmer_Id: _farmerId ?? widget.uid, // Fallback to widget.uid if _farmerId is null
        );

        // Convert to map for Firestore
        final bankDetailsMap = bankDataToSave.toMap();

        // Update bank details in Firestore
        await _bankDetailService.updateUserBankDetails(widget.uid, bankDetailsMap, context);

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
      } finally {
        if (mounted) {
          setState(() => _isSaving = false);
        }
      }
    }
  }

  @override
  void dispose() {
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
          title: const Text('Bank Details', style: TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.bold)),
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.black), onPressed: () => Navigator.of(context).pop()),
        ),
        body: const Center(child: CircularProgressIndicator(color: Color(0xFF5C8D69))),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Bank Details', style: TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.black), onPressed: () => Navigator.of(context).pop()),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
            // Added Form widget here
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  _buildTextField(_bankNameController, 'Bank Name', 'Enter bank name'),
                  const SizedBox(height: 16),
                  _buildTextField(_accountHolderNameController, 'Account Holder Name', 'Enter account holder name'),
                  const SizedBox(height: 16),
                  _buildTextField(_accountNumberController, 'Account Number', 'Enter account number', keyboardType: TextInputType.number),
                  const SizedBox(height: 16),
                  _buildTextField(_branchController, 'Branch Name', 'Enter branch name'),
                  const SizedBox(height: 32),
                  _isSaving
                      ? const Center(child: CircularProgressIndicator(color: Color(0xFF5C8D69)))
                      : ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF5C8D69),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    onPressed: _submitForm,
                    child: const Text('Save Details', style: TextStyle(fontSize: 16, color: Colors.white)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, String hint, {TextInputType keyboardType = TextInputType.text}) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFF5C8D69), width: 2),
        ),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter $label';
        }
        return null;
      },
    );
  }
}
