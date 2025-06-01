import 'package:flutter/material.dart';
import '../models/bankdataModel.dart'; // Assuming BankDataModel is in 'models'
import '../notification_service.dart';
import '../util/bankdetail.dart';   // Assuming ManageBankDetails is in 'util'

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
  String? _farmerId;

  bool isLoading = true;
  bool _isSaving = false;
  bool _displayMissingDetailsPrompt = false; // New state variable for the prompt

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
    setState(() {
      isLoading = true;
      _displayMissingDetailsPrompt = false; // Reset prompt visibility on load
    });
    try {
      BankDataModel? bankData = await _bankDetailService.loadUserBankData(widget.uid, context);
      if (bankData != null && mounted) {
        setState(() {
          _bankNameController.text = bankData.bankname;
          _accountNumberController.text = bankData.bankAccountNumber;
          _accountHolderNameController.text = bankData.accountHolder;
          _branchController.text = bankData.bankBranch;
          _farmerId = bankData.farmer_Id;
          _displayMissingDetailsPrompt = false; // Data found, hide prompt
        });
      } else if (mounted) {
        // BankData is null, and no error occurred during fetch means details were not found.
        setState(() {
          _displayMissingDetailsPrompt = true; // Show the persistent prompt
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading bank details: $e. You may need to fill them manually.')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  // Called when any form field changes
  void _onFormFieldChanged(String value) {
    if (_displayMissingDetailsPrompt && mounted) {
      setState(() {
        _displayMissingDetailsPrompt = false; // Hide prompt on first interaction
      });
    }
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate()) {
      // Show confirmation dialog
      bool? confirm = await showDialog<bool>(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text('Confirm Bank Details'),
            content: const Text('Are you sure you want to save these bank details? Please verify all information before proceeding.'),
            actions: <Widget>[
              TextButton(
                onPressed: () => Navigator.of(context).pop(false), // Cancel
                child: const Text('Cancel', style: TextStyle(color: Colors.red)),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true), // Confirm
                child: const Text('Confirm', style: TextStyle(color: Color(0xFF5C8D69))),
              ),
            ],
          );
        },
      );

      // Proceed only if the user confirms
      if (confirm != true) return;

      if (!mounted) return;
      setState(() => _isSaving = true);

      try {
        final bankDataToSave = BankDataModel(
          bankname: _bankNameController.text.trim(),
          bankAccountNumber: _accountNumberController.text.trim(),
          accountHolder: _accountHolderNameController.text.trim(),
          bankBranch: _branchController.text.trim(),
          farmer_Id: _farmerId ?? widget.uid,
        );
        final bankDetailsMap = bankDataToSave.toMap();
        await _bankDetailService.updateUserBankDetails(widget.uid, bankDetailsMap, context);

        if (mounted) {
          NotificationService.showLocalNotification(
            title: 'Bank details Update',
            body: 'Your Bank details has been Updated successfully',
          );
          if (Navigator.canPop(context)) {
            Navigator.pop(context);
          }
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error saving bank details: $e')),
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
        body: const Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF5C8D69)))),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Bank Details', style: TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.black), onPressed: () {
          if (Navigator.canPop(context)) {
            Navigator.of(context).pop();
          }
        }),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  // Conditional Prompt Message
                  if (_displayMissingDetailsPrompt)
                    Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12.0),
                          margin: const EdgeInsets.only(bottom: 20.0),
                          decoration: BoxDecoration(
                              color: const Color(0xFFFFF3E0), // A light orange/amber accent
                              borderRadius: BorderRadius.circular(8.0),
                              border: Border.all(color: const Color(0xFFFFE0B2)) // A slightly darker border
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.info_outline, color: Colors.orange.shade700, size: 24),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  "Your bank details are not yet saved. Please fill out the form below.",
                                  style: TextStyle(color: Colors.orange.shade800, fontSize: 14.5, fontWeight: FontWeight.w500),
                                  textAlign: TextAlign.start,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(12.0),
                          margin: const EdgeInsets.only(bottom: 20.0),
                          decoration: BoxDecoration(
                              color: const Color(0xFFFFF3E0), // A light orange/amber accent
                              borderRadius: BorderRadius.circular(8.0),
                              border: Border.all(color: const Color(0xFFFFE0B2)) // A slightly darker border
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.info_outline, color: Colors.red.shade700, size: 24),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  "Make sure to double check the band details before saving the details",
                                  style: TextStyle(color: Colors.red.shade800, fontSize: 14.5, fontWeight: FontWeight.w500),
                                  textAlign: TextAlign.start,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                  _buildTextField(
                    _bankNameController,
                    'Bank Name',
                    'Enter bank name',
                    onChanged: _onFormFieldChanged,
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    _accountHolderNameController,
                    'Account Holder Name',
                    'Enter account holder name',
                    onChanged: _onFormFieldChanged,
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    _accountNumberController,
                    'Account Number',
                    'Enter account number',
                    keyboardType: TextInputType.number,
                    onChanged: _onFormFieldChanged,
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    _branchController,
                    'Branch Name',
                    'Enter branch name',
                    onChanged: _onFormFieldChanged,
                  ),
                  const SizedBox(height: 32),
                  _isSaving
                      ? const Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF5C8D69))))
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

  Widget _buildTextField(
      TextEditingController controller,
      String label,
      String hint, {
        TextInputType keyboardType = TextInputType.text,
        // Add onChanged parameter
        ValueChanged<String>? onChanged,
      }) {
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
      // Call the passed onChanged callback
      onChanged: onChanged,
    );
  }
}