import 'package:flutter/material.dart';

import '../profile/bankdetails.dart';
import '../util/util.dart';

// This function will display the bank details prompt dialog.
void showBankDetailsPromptDialog(BuildContext context) {
  showDialog(
    context: context,
    barrierDismissible: false, // User must tap a button to dismiss
    builder: (BuildContext context) {
      return AlertDialog(
        title: const Text(
          'Bank Details Required',
          textAlign: TextAlign.center,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min, // Make the column take minimum space
          children: <Widget>[
            Icon(
              Icons.account_balance, // A suitable icon for bank details
              color: Colors.blueAccent,
              size: 48.0,
            ),
            const SizedBox(height: 16.0),
            const Text(
              'To complete your profile, please provide your bank account details.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () {
              Navigator.of(context).pop(); // Dismiss the dialog
              // Optional: Add any logic here if the user chooses "Not Now"
              print('User chose to fill bank details later.');
            },
            child: const Text('Not Now'),
          ),
          TextButton(
            onPressed: () async {
              try {
                Navigator.of(context).pop(); // Close the dialog first
                String? userId = await getUserId();
                if (userId != null) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => BankDataScreen(uid: userId),
                    ),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('User ID not found')),
                  );
                }
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Error: $e')),
                );
              }
            },
            child: const Text('Fill Now'),
          ),
        ],
      );
    },
  );
}