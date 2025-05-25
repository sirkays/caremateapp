import 'dart:io';
import 'package:caremate/Widget/buttons.dart';
import 'package:caremate/Widget/textfields.dart';
import 'package:caremate/caregiver_info/others.dart';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

class EducationDetailsPage extends StatefulWidget {
  final String userUid;
  const EducationDetailsPage({
    super.key,
    required this.userUid
  });

  @override
  State<EducationDetailsPage> createState() => _EducationDetailsPageState();
}

class _EducationDetailsPageState extends State<EducationDetailsPage> {
  final _formKey = GlobalKey<FormState>();

  final _courseController = TextEditingController();
  final _universityController = TextEditingController();
  final _yearController = TextEditingController();

  Future<void> _loadUserData() async {
    var box = await Hive.openBox('userData_${widget.userUid}');
    final userData = Map<String, dynamic>.from(box.get('userEducation', defaultValue: {}));

    if (userData.isNotEmpty) {
      setState(() {
        _courseController.text = userData['course'] ?? '';
        _universityController.text = userData['university'] ?? '';
        _yearController.text = userData['year'] ?? '';
      });
    }
  }

  void moveNext(BuildContext context) async {
    if (_formKey.currentState!.validate()) {
      var box = await Hive.openBox('userData_${widget.userUid}');

      Map<String, dynamic> userData = {
        "course": _courseController.text,
        "university": _universityController.text,
        "year": _yearController.text,
      };

      await box.put('userEducation', userData);

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => OtherInfoPage(userUid: widget.userUid), // Replace with the actual next page
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Education Details'),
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
                  "Step 7 of 8",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(
                  height: 10,
                ),
                const Text("Filling Education Detail.",
                  style: TextStyle(fontSize: 14),
                ),
                const SizedBox(height: 20),
                MyTextCustomField(
                  controller: _courseController,
                  labelText: 'Course of Study',
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your course of study';
                    }
                    return null;
                  },
                  click: () {  },
                ),
                const SizedBox(height: 16),
                MyTextCustomField(
                  controller: _universityController,
                  labelText: 'University Attended',
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter university attended';
                    }
                    return null;
                  }, click: () {  },
                ),
                const SizedBox(height: 16),
                MyTextCustomField(
                  controller: _yearController,
                  labelText: 'Year of Graduation',
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your bank name';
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
    _courseController.dispose();
    _universityController.dispose();
    _yearController.dispose();
    super.dispose();
  }
}
