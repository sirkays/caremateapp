import 'package:caremate/caregiver_info/_responsive_form.dart';
import 'package:caremate/caregiver_info/others.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive/hive.dart';

class EducationDetailsPage extends StatefulWidget {
  final String userUid;
  const EducationDetailsPage({super.key, required this.userUid});

  @override
  State<EducationDetailsPage> createState() => _EducationDetailsPageState();
}

class _EducationDetailsPageState extends State<EducationDetailsPage> {
  final _formKey = GlobalKey<FormState>();
  final _courseController = TextEditingController();
  final _universityController = TextEditingController();
  final _yearController = TextEditingController();

  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  @override
  void dispose() {
    _courseController.dispose();
    _universityController.dispose();
    _yearController.dispose();
    super.dispose();
  }

  Future<void> _loadUserData() async {
    final box = await Hive.openBox('userData_${widget.userUid}');
    final userData = Map<String, dynamic>.from(
      box.get('userEducation', defaultValue: <String, dynamic>{}),
    );

    if (!mounted) return;

    setState(() {
      _courseController.text = (userData['course'] ?? '').toString();
      _universityController.text = (userData['university'] ?? '').toString();
      _yearController.text = (userData['year'] ?? '').toString();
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
      await box.put('userEducation', <String, dynamic>{
        'course': _courseController.text.trim(),
        'university': _universityController.text.trim(),
        'year': _yearController.text.trim(),
      });

      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => OtherInfoPage(userUid: widget.userUid),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  String? _validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter $fieldName';
    }
    return null;
  }

  String? _validateYear(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'Please enter year of graduation';
    }
    if (text.length != 4) {
      return 'Enter a valid 4-digit year';
    }

    final year = int.tryParse(text);
    final currentYear = DateTime.now().year;

    if (year == null) {
      return 'Enter a valid year';
    }
    if (year < 1950 || year > currentYear + 10) {
      return 'Enter a realistic graduation year';
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveFormScaffold(
      title: 'Education details',
      step: 7,
      totalSteps: 8,
      subtitle:
      'Add your academic background in a simpler layout that fits phones, tablets and desktops.',
      isLoading: _isLoading,
      children: [
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              sectionTitle(
                'Academic background',
                subtitle:
                'This helps present your training and formal education clearly.',
                icon: Icons.school_outlined,
              ),
              TextFormField(
                controller: _courseController,
                textCapitalization: TextCapitalization.words,
                decoration: appInputDecoration(
                  context,
                  'Course of study',
                  prefixIcon: const Icon(Icons.menu_book_outlined),
                ),
                validator: (value) => _validateRequired(value, 'your course of study'),
              ),
              const SizedBox(height: 16),
              responsiveRow(
                context,
                [
                  TextFormField(
                    controller: _universityController,
                    textCapitalization: TextCapitalization.words,
                    decoration: appInputDecoration(
                      context,
                      'University attended',
                      prefixIcon: const Icon(Icons.account_balance_outlined),
                    ),
                    validator: (value) =>
                        _validateRequired(value, 'university attended'),
                  ),
                  TextFormField(
                    controller: _yearController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(4),
                    ],
                    decoration: appInputDecoration(
                      context,
                      'Year of graduation',
                      prefixIcon: const Icon(Icons.calendar_today_outlined),
                    ),
                    validator: _validateYear,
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