import 'dart:io';
import 'package:caremate/Widget/buttons.dart';
import 'package:caremate/Widget/textfields.dart';
import 'package:caremate/caregiver_info/availability.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:file_picker/file_picker.dart';

class ProfessionalDetailsPage extends StatefulWidget {
  final String userUid;
  const ProfessionalDetailsPage({
    super.key,
    required this.userUid
  });

  @override
  State<ProfessionalDetailsPage> createState() => _CaregiverFormScreenState();
}

class _CaregiverFormScreenState extends State<ProfessionalDetailsPage> {
  final _formKey = GlobalKey<FormState>();

  String _qualificationsUpload = "";
  bool _showQualificationError = false;

  final TextEditingController _experienceController = TextEditingController();
  final TextEditingController _skillsController = TextEditingController();

  List<Map<String, String>> allSkills = [];
  List<Map<String, String>> selectedSkills = [];
  String _uploadedFilePath = "";

  @override
  void initState() {
    super.initState();
    _fetchSkills();
    _loadUserData();

  }

  Future<void> _loadUserData() async {
    var box = await Hive.openBox('userData_${widget.userUid}');
    final userData = Map<String, dynamic>.from(
        box.get('userProfessional', defaultValue: {}));

    if (userData.isNotEmpty) {
      setState(() {
        _qualificationsUpload = userData['qualificationFilePath'] ?? '';
        _experienceController.text = userData['experience'] ?? '';
        for (Map skill in userData['skill']){
          _selectSkill(skill['id'], skill['name']);
        }

        //_skillsController.text = userData['skill'] ?? '';
        _uploadedFilePath = userData['uploadedFilePath'] ?? '';
      });
    }
  }

  void moveNext(BuildContext context) async {
    setState(() {
      _showQualificationError = _qualificationsUpload.isEmpty;
    });

    if (_formKey.currentState!.validate() && !_showQualificationError) {
      String messageAlert = "";
      if (_experienceController.text.isNotEmpty &&
          _skillsController.text.isNotEmpty) {
        var box = await Hive.openBox('userData_${widget.userUid}');
        Map<String, dynamic> userData = {
          "qualificationFilePath": _qualificationsUpload,
          "experience": _experienceController.text.trim(),
          "skill": selectedSkills,
          "uploadedFilePath": _uploadedFilePath,
        };

        await box.put('userProfessional', userData);

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => AvailabilityPage(userUid: widget.userUid),
          ),
        );
      } else {
        messageAlert = "All details are required";
      }
      if (messageAlert != "") {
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
              messageAlert,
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
                child: const Text("OK"),
              ),
            ],
          ),
        );
      }
    }
  }

  Future<void> _pickFile(Function(String) onFilePicked,
      {bool isValidated = false}) async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'pdf'],
    );

    if (result != null && result.files.single.path != null) {
      File file = File(result.files.single.path!);
      int fileSize = await file.length();
      if (fileSize <= 500 * 1024) {
        setState(() {
          onFilePicked(result.files.single.path!);
          if (isValidated) {
            _showQualificationError = false;
          }
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('File size must not exceed 500KB.')),
        );
      }
    }
  }


  Future<void> _fetchSkills() async {
    var box = await Hive.openBox('userData_${widget.userUid}');
    final userData = Map<String, dynamic>.from(
        box.get('userProfessional', defaultValue: {}));

    QuerySnapshot snapshot =
    await FirebaseFirestore.instance.collection('specialized_skills').get();

    List<dynamic> selectedSkills = userData['skill'] ?? [];

    List<String> selectedSkillIds = selectedSkills
        .map((skill) => skill['id'].toString())
        .cast<String>()
        .toList();

    setState(() {
      allSkills = snapshot.docs
          .map((doc) => {
        'id': doc.id,
        'name': doc['name'].toString(),
      })
          .where((skill) => !selectedSkillIds.contains(skill['id']))
          .toList();
    });
  }


  void _selectSkill(String id, String name) {
    setState(() {
      selectedSkills.add({'id': id, 'name': name});
      allSkills.removeWhere((skill) => skill['id'] == id);
    });
  }

  void _removeSkill(String id, String name) {
    setState(() {
      allSkills.add({'id': id, 'name': name});
      selectedSkills.removeWhere((skill) => skill['id'] == id);
    });
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Caregiver Professional Detail'),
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
                  "Step 2 of 7",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                const Text(
                  "Fill in your professional information. Provide licenses if available for qualification and certification.",
                  style: TextStyle(fontSize: 14),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Qualifications:',
                  style: TextStyle(fontSize: 16),
                ),
                GestureDetector(
                  onTap: () => _pickFile((path) => _qualificationsUpload = path,
                      isValidated: true),
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.black),
                      borderRadius: BorderRadius.circular(8),
                      color: Colors.white38,
                    ),
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        const Icon(Icons.attach_file, color: Colors.blue),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _qualificationsUpload.isNotEmpty
                                ? 'Selected File: ${_qualificationsUpload.split('/').last}'
                                : 'Tap to upload a license (JPG, PDF, max 500KB)',
                            style: const TextStyle(fontSize: 16),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (_showQualificationError)
                  const Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: Text(
                      'Please upload your qualifications file.',
                      style: TextStyle(color: Colors.red, fontSize: 12),
                    ),
                  ),
                const SizedBox(height: 16),
                const Text(
                  'Licenses (if any):',
                  style: TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: () => _pickFile((path) => _uploadedFilePath = path),
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.black),
                      borderRadius: BorderRadius.circular(8),
                      color: Colors.white38,
                    ),
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        const Icon(Icons.attach_file, color: Colors.blue),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _uploadedFilePath.isNotEmpty
                                ? 'Selected File: ${_uploadedFilePath.split('/').last}'
                                : 'Tap to upload a license (JPG, PDF, max 500KB)',
                            style: const TextStyle(fontSize: 16),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 23),
                MyTextCustomField(
                  controller: _experienceController,
                  click: () {},
                  labelText: 'Work Experience',
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please provide details about your work experience.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                DropdownMenu(
                  controller: _skillsController,
                  textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                  width: MediaQuery.of(context).size.width - 30,
                  initialSelection: "none",
                  dropdownMenuEntries: [
                    const DropdownMenuEntry(value: "none", label: 'Select Specialized Skill'),
                    ...allSkills.map((skill) => DropdownMenuEntry(
                      value: skill['id']!,
                      label: skill['name']!,
                    )),
                  ],
                  onSelected: (value) {
                    if (value != null && value != "none") {
                      String selectedName =
                      allSkills.firstWhere((skill) => skill['id'] == value)['name']!;
                      _selectSkill(value, selectedName);
                    }
                  },
                ),
                const SizedBox(height: 20),
                Wrap(
                  spacing: 8,
                  children: selectedSkills
                      .map((skill) => Chip(
                    label: Text(skill['name']!),
                    deleteIcon: const Icon(Icons.cancel, size: 18),
                    onDeleted: () => _removeSkill(skill['id']!, skill['name']!),
                  ))
                      .toList(),
                ),
                const SizedBox(height: 16),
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
  void dispose() {
    _experienceController.dispose();
    _skillsController.dispose();
    super.dispose();
  }
}
