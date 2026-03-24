import 'package:caremate/caregiver_info/_responsive_form.dart';
import 'package:caremate/caregiver_info/education.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive/hive.dart';

class BankingDetailsPage extends StatefulWidget {
  final String userUid;
  const BankingDetailsPage({super.key, required this.userUid});

  @override
  State<BankingDetailsPage> createState() => _BankingDetailsPageState();
}

class _BankingDetailsPageState extends State<BankingDetailsPage> {
  final _formKey = GlobalKey<FormState>();
  final _accountNumberController = TextEditingController();
  final _accountNameController = TextEditingController();
  final _bankNameController = TextEditingController();
  final _taxIdController = TextEditingController();

  bool _isLoading = true;
  bool _isSaving = false;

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

  Future<void> _loadUserData() async {
    final box = await Hive.openBox('userData_${widget.userUid}');
    final userData = Map<String, dynamic>.from(
      box.get('userBanking', defaultValue: <String, dynamic>{}),
    );

    if (!mounted) return;

    setState(() {
      _accountNumberController.text =
          (userData['accountNumber'] ?? '').toString();
      _accountNameController.text =
          (userData['accountName'] ?? '').toString();
      _bankNameController.text = (userData['bankName'] ?? '').toString();
      _taxIdController.text = (userData['taxId'] ?? '').toString();
      _isLoading = false;
    });
  }

  Future<void> _moveNext() async {
    final form = _formKey.currentState;
    if (form == null) {
      showAppMessage(context, 'Form is not ready.', error: true);
      return;
    }

    if (!form.validate()) return;

    setState(() => _isSaving = true);

    try {
      final box = await Hive.openBox('userData_${widget.userUid}');
      await box.put('userBanking', <String, dynamic>{
        'accountNumber': _accountNumberController.text.trim(),
        'accountName': _accountNameController.text.trim(),
        'bankName': _bankNameController.text.trim(),
        'taxId': _taxIdController.text.trim(),
      });

      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => EducationDetailsPage(userUid: widget.userUid),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  String? _validateAccountNumber(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'Please enter account number';
    }
    if (text.length < 10) {
      return 'Account number must be at least 10 digits';
    }
    return null;
  }

  String? _validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter $fieldName';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveFormScaffold(
      title: 'Banking details',
      step: 6,
      totalSteps: 8,
      subtitle: 'Add your payout details in a clean, more reliable form layout.',
      isLoading: _isLoading,
      children: [
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              sectionTitle(
                'Payment information',
                subtitle:
                'These details are used for payment setup and identity checks.',
                icon: Icons.account_balance_wallet_outlined,
              ),
              responsiveRow(
                context,
                [
                  TextFormField(
                    controller: _accountNumberController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(20),
                    ],
                    decoration: appInputDecoration(
                      context,
                      'Account number',
                      hint: 'Enter account number',
                      prefixIcon: const Icon(Icons.numbers_rounded),
                    ),
                    validator: _validateAccountNumber,
                  ),
                  TextFormField(
                    controller: _accountNameController,
                    textCapitalization: TextCapitalization.words,
                    decoration: appInputDecoration(
                      context,
                      'Account name',
                      hint: 'Enter account name',
                      prefixIcon: const Icon(Icons.badge_outlined),
                    ),
                    validator: (value) =>
                        _validateRequired(value, 'account name'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              responsiveRow(
                context,
                [
                  TextFormField(
                    controller: _bankNameController,
                    textCapitalization: TextCapitalization.words,
                    decoration: appInputDecoration(
                      context,
                      'Bank name',
                      hint: 'Enter bank name',
                      prefixIcon: const Icon(Icons.account_balance_outlined),
                    ),
                    validator: (value) =>
                        _validateRequired(value, 'bank name'),
                  ),
                  TextFormField(
                    controller: _taxIdController,
                    decoration: appInputDecoration(
                      context,
                      'Tax ID',
                      hint: 'Optional tax identification number',
                      prefixIcon: const Icon(Icons.receipt_long_outlined),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              AppPrimaryButton(
                text: 'Save and continue',
                onPressed: _isSaving ? null : _moveNext,
                isLoading: _isSaving,
              ),
            ],
          ),
        ),
      ],
    );
  }
}