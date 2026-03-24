import 'package:caremate/Widget/phonefields.dart';
import 'package:caremate/caregiver_info/_responsive_form.dart';
import 'package:caremate/caregiver_info/professional_detail.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive/hive.dart';

class UserDetailsPage extends StatefulWidget {
  const UserDetailsPage({super.key});

  @override
  State<UserDetailsPage> createState() => _UserDetailsPageState();
}

class _UserDetailsPageState extends State<UserDetailsPage> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();
  final _aboutYouController = TextEditingController();

  String? _selectedGender;
  bool _isLoading = true;
  final User? currentUser = FirebaseAuth.instance.currentUser;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    _aboutYouController.dispose();
    super.dispose();
  }

  Future<void> _loadUserData() async {
    final box = await Hive.openBox('userData_${currentUser?.uid}');
    final userData = Map<String, dynamic>.from(
      box.get('userInfo', defaultValue: <String, dynamic>{}),
    );

    String fullName = '';
    try {
      final doc = await FirebaseFirestore.instance
          .collection('Users')
          .doc(currentUser?.uid)
          .get();
      if (doc.exists && doc.data()?['fullName'] != null) {
        fullName = doc.data()!['fullName'] as String;
      }
    } catch (_) {}

    if (!mounted) return;
    setState(() {
      _fullNameController.text = fullName.isNotEmpty
          ? fullName
          : (userData['fullName'] as String? ?? currentUser?.email ?? '');
      _addressController.text = userData['address'] ?? '';
      _selectedGender = (userData['gender'] as String?)?.isNotEmpty == true
          ? userData['gender']
          : null;
      _phoneController.text = userData['phone'] ?? '';
      _aboutYouController.text = userData['aboutYou'] ?? '';
      _isLoading = false;
    });
  }

  Future<void> _moveNext() async {
    if (!_formKey.currentState!.validate()) return;
    final uid = currentUser?.uid;
    if (uid == null) {
      showAppMessage(context, 'Unable to identify the current user.', error: true);
      return;
    }

    final box = await Hive.openBox('userData_$uid');
    await box.put('userInfo', <String, dynamic>{
      'fullName': _fullNameController.text.trim(),
      'address': _addressController.text.trim(),
      'gender': _selectedGender ?? '',
      'phone': _phoneController.text.trim(),
      'aboutYou': _aboutYouController.text.trim(),
    });

    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProfessionalDetailsPage(userUid: uid),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveFormScaffold(
      title: 'Caregiver basic details',
      step: 1,
      totalSteps: 8,
      subtitle: 'Enter your personal details so your caregiver profile starts with clear and trustworthy information.',
      isLoading: _isLoading,
      children: [
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              sectionTitle(
                'Personal information',
                subtitle: 'These details help families understand who you are and how to contact you.',
                icon: Icons.person_outline_rounded,
              ),
              responsiveRow(
                context,
                [
                  TextFormField(
                    controller: _fullNameController,
                    readOnly: true,
                    decoration: appInputDecoration(
                      context,
                      'Full name',
                      hint: 'Loaded from your profile',
                      prefixIcon: const Icon(Icons.badge_outlined),
                    ),
                  ),
                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(15),
                    ],
                    decoration: appInputDecoration(
                      context,
                      'Phone number',
                      hint: 'Enter active phone number',
                      prefixIcon: const Icon(Icons.phone_outlined),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please provide your phone number';
                      }
                      if (value.trim().length < 10) {
                        return 'Phone number must be at least 10 digits';
                      }
                      return null;
                    },
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _addressController,
                maxLines: 2,
                decoration: appInputDecoration(
                  context,
                  'House address',
                  hint: 'Enter your residential address',
                  prefixIcon: const Icon(Icons.home_outlined),
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Please provide your house address'
                    : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedGender,
                dropdownColor: Colors.white,
                style: const TextStyle(color: Colors.black),
                decoration: appInputDecoration(
                  context,
                  'Gender',
                  prefixIcon: const Icon(Icons.people_outline_rounded),
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'male',
                    child: Text('Male', style: TextStyle(color: Colors.black)),
                  ),
                  DropdownMenuItem(
                    value: 'female',
                    child: Text('Female', style: TextStyle(color: Colors.black)),
                  ),
                  DropdownMenuItem(
                    value: 'others',
                    child: Text('Others', style: TextStyle(color: Colors.black)),
                  ),
                ],
                onChanged: (value) => setState(() => _selectedGender = value),
                validator: (value) => value == null || value.isEmpty
                    ? 'Please select your gender'
                    : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _aboutYouController,
                maxLines: 5,
                minLines: 4,
                decoration: appInputDecoration(
                  context,
                  'About you',
                  hint: 'Briefly describe your personality, strengths, and caregiving style',
                  prefixIcon: const Padding(
                    padding: EdgeInsets.only(bottom: 60),
                    child: Icon(Icons.edit_note_rounded),
                  ),
                ),
              ),
              const SizedBox(height: 28),
              AppPrimaryButton(
                text: 'Save and continue',
                onPressed: _moveNext,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
