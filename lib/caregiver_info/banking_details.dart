import 'dart:io';
import 'package:caremate/Widget/buttons.dart';
import 'package:caremate/Widget/phonefields.dart';
import 'package:caremate/Widget/textfields.dart';
import 'package:caremate/caregiver_info/education.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive/hive.dart';

class BankingDetailsPage extends StatefulWidget {
  final String userUid;
  const BankingDetailsPage({
    super.key,
    required this.userUid
  });

  @override
  State<BankingDetailsPage> createState() => _BankingDetailsPageState();
}

class _BankingDetailsPageState extends State<BankingDetailsPage> {
  final _formKey = GlobalKey<FormState>();

  final _accountNumberController = TextEditingController();
  final _accountNameController = TextEditingController();
  final _bankNameController = TextEditingController();
  final _taxIdController = TextEditingController();

  Future<void> _loadUserData() async {
    var box = await Hive.openBox('userData_${widget.userUid}');
    final userData = Map<String, dynamic>.from(box.get('userBanking', defaultValue: {}));

    if (userData.isNotEmpty) {
      setState(() {
        _accountNumberController.text = userData['accountNumber'] ?? '';
        _accountNameController.text = userData['accountName'] ?? '';
        _bankNameController.text = userData['bankName'] ?? '';
        _taxIdController.text = userData['taxId'] ?? '';
      });
    }
  }

  void moveNext(BuildContext context) async {
    if (_formKey.currentState!.validate()) {
      var box = await Hive.openBox('userData_${widget.userUid}');

      Map<String, dynamic> userData = {
        "accountNumber": _accountNumberController.text,
        "accountName": _accountNameController.text,
        "bankName": _bankNameController.text,
        "taxId": _taxIdController.text,
      };

      await box.put('userBanking', userData);

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => EducationDetailsPage(userUid: widget.userUid), // Replace with the actual next page
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Banking Details'),
        surfaceTintColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Step 6 of 7",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(
                  height: 10,
                ),
                const Text("Filling bank details and TIN.",
                  style: TextStyle(fontSize: 14),
                ),
                const SizedBox(height: 20),
                MyPhoneCustomField(
                  controller: _accountNumberController,
                  labelText: 'Phone Number',
                  click: () {},
                  keyboardtype: TextInputType.phone,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(15),
                  ],
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please provide your account number';
                    }
                    if (!RegExp(r'^\d+$').hasMatch(value)) {
                      return 'Only numbers are allowed';
                    }
                    if (value.length < 12) {
                      return 'Account must be at least 12 digits';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                MyTextCustomField(
                  controller: _accountNameController,
                  labelText: 'Account Name',
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your account name';
                    }
                    return null;
                  }, click: () {  },
                ),
                const SizedBox(height: 16),
                MyTextCustomField(
                  controller: _bankNameController,
                  labelText: 'Bank Name',
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your bank name';
                    }
                    return null;
                  }, click: () {  },
                ),
                const SizedBox(height: 16),
                MyTextCustomField(
                  controller: _taxIdController,
                  labelText: 'Tax Identification Number',
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your tax ID';
                    }
                    return null;
                  }, click: () {  },
                ),
                const SizedBox(height: 20),
                MyButton(
                  btnName: "Next",
                  click: () => moveNext(context),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  @override
  void dispose() {
    _accountNumberController.dispose();
    _accountNameController.dispose();
    _bankNameController.dispose();
    _taxIdController.dispose();
    super.dispose();
  }
}
