import 'package:caremate/Widget/buttons.dart';
import 'package:caremate/Widget/phonefields.dart';
import 'package:caremate/Widget/textfields.dart';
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
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _genderController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _aboutYouController = TextEditingController(); // New controller
  User? currentUser = FirebaseAuth.instance.currentUser;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadUserData();
    });
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _addressController.dispose();
    _genderController.dispose();
    _phoneController.dispose();
    _aboutYouController.dispose(); // Dispose the new controller
    super.dispose();
  }

  Future<void> _loadUserData() async {
    // 1. Open the Hive box and grab whatever’s already been saved
    final box = await Hive.openBox('userData_${currentUser?.uid}');
    final Map<String, dynamic> userData = Map<String, dynamic>.from(
      box.get('userInfo', defaultValue: <String, dynamic>{}),
    );

    // 2. Try to load fresh fullName from Firestore
    String fullName = '';
    try {
      final doc = await FirebaseFirestore.instance
          .collection('Users')
          .doc(currentUser!.uid)
          .get();

      if (doc.exists && doc.data()!.containsKey('fullName')) {
        fullName = doc.data()!['fullName'] as String;
      }
    } catch (e) {
      debugPrint('Error fetching fullName from Firestore: $e');
    }

    // 3. If Firestore didn’t yield anything, fall back to Hive or email
    fullName = fullName.isNotEmpty
        ? fullName
        : (userData['fullName'] as String? ?? currentUser?.email ?? '');

    // 4. Populate your controllers
    if (userData.isNotEmpty) {
      setState(() {
        _fullNameController.text = fullName;
        _addressController.text = userData['address'] ?? '';
        _genderController.text = userData['gender'] ?? '';
        _phoneController.text = userData['phone'] ?? '';
        _aboutYouController.text = userData['aboutYou'] ?? '';
      });
    }
  }


  Future<Map<String, dynamic>> getUserData() async {
    var box = await Hive.openBox('userData_${currentUser?.uid}');
    return Map<String, dynamic>.from(box.get('userInfo', defaultValue: {}));
  }

  void moveNext(BuildContext context) async {
    if (!_formKey.currentState!.validate()) return;

    if (_addressController.text.isEmpty ||
        _genderController.text.trim() == 'none' ||
        _phoneController.text.isEmpty) {
      _showAlert(context, "All details are required");
      return;
    }

    String fullName = currentUser?.email ?? '';

    try {
      // Fetch the user document from Firestore
      final doc = await FirebaseFirestore.instance
          .collection('Users')
          .doc(currentUser!.uid)
          .get();

      if (doc.exists && doc.data()!.containsKey('fullName')) {
        fullName = doc.data()!['fullName'] as String;
      }
    } catch (e) {
      // You might want to log this error or show a message
      debugPrint('Error fetching fullName: $e');
    }

    // Open a Hive box scoped to this user
    final box = await Hive.openBox('userData_${currentUser!.uid}');

    final userData = <String, dynamic>{
      'fullName': fullName,
      'address': _addressController.text.trim(),
      'gender': _genderController.text.trim(),
      'phone': _phoneController.text.trim(),
      'aboutYou': _aboutYouController.text.trim(),
    };

    await box.put('userInfo', userData);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProfessionalDetailsPage(userUid: currentUser!.uid),
      ),
    );
  }

  void _showAlert(BuildContext context, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        backgroundColor: Colors.white,
        title: const Row(
          children: [
            Icon(Icons.info, color: Colors.blue),
            SizedBox(width: 8),
            Text(
              "Information",
              style: TextStyle(
                color: Colors.blue,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
          ],
        ),
        content: Text(
          message,
          style: const TextStyle(fontSize: 16, color: Colors.black87),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text("OK"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('CareGiver Basic Detail'),
        surfaceTintColor: Colors.white,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return GestureDetector(
            onTap: () => FocusScope.of(context).unfocus(), // Dismiss keyboard when tapping outside
            child: SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Step 1 of 8",
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          "Fill in basic information about you.",
                          style: TextStyle(fontSize: 14),
                        ),
                        /*const SizedBox(height: 20),
                        MyTextCustomField(
                          controller: _fullNameController,
                          labelText: 'Full Name',
                          click: () {},
                          validator: (value) => value == null || value.isEmpty
                              ? 'Please provide your full name.'
                              : null,
                        ),*/
                        SizedBox(height: 16),
                        MyTextCustomField(
                          controller: _addressController,
                          labelText: 'House Address',
                          click: () {},
                          validator: (value) => value == null || value.isEmpty
                              ? 'Please provide your house address.'
                              : null,
                        ),
                        SizedBox(height: 16),
                        MyPhoneCustomField(
                          controller: _phoneController,
                          labelText: 'Phone Number',
                          click: () {},
                          keyboardtype: TextInputType.phone,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(15),
                          ],
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please provide your phone number';
                            }
                            if (!RegExp(r'^\d+$').hasMatch(value)) {
                              return 'Only numbers are allowed';
                            }
                            if (value.length < 10) {
                              return 'Phone number must be at least 10 digits';
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: 16),
                        DropdownMenu(
                          controller: _genderController,
                          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                          width: MediaQuery.of(context).size.width - 30,
                          initialSelection: "none",
                          dropdownMenuEntries: const [
                            DropdownMenuEntry(value: "none", label: 'Select Gender'),
                            DropdownMenuEntry(value: "male", label: 'Male'),
                            DropdownMenuEntry(value: "female", label: 'Female'),
                            DropdownMenuEntry(value: "others", label: 'Others'),
                          ],
                          onSelected: (value) {},
                        ),
                        const SizedBox(height: 16),
                        MyTextCustomField(
                          controller: _aboutYouController,
                          labelText: 'Tell us about you',
                          click: () {},
                          validator: (value) => value == null || value.isEmpty
                              ? 'Please tell us about you.'
                              : null,
                        ),

                        const SizedBox(height: 25),

                        MyButton(
                          btnName: "Next",
                          click: () => moveNext(context),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
