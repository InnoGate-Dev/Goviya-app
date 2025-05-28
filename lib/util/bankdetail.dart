import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class ManageBankDetails{
  Future<void> updateUserBankDetails(BuildContext context)async{
    try{

    }catch(e){
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error : $e')),
      );
    }
  }
}