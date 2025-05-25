import 'dart:io';
import 'package:caremate/Widget/buttons.dart';
import 'package:caremate/caregiver_info/health.dart';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';

class BackgroundChecksPage extends StatefulWidget {
  final String userUid;
  const BackgroundChecksPage({
    super.key,
    required this.userUid
  });

  @override
  State<BackgroundChecksPage> createState() => _BackgroundChecksPage();
}

class _BackgroundChecksPage extends State<BackgroundChecksPage> {
  final _formKey = GlobalKey<FormState>();

  String _uploadedProofOfIdentityPath = "";
  String _uploadedLicensePath = "";
  String _uploadedCriminalBackgroundCheckPath = "";
  String _uploadedRightToWorkPath = "";
  String _uploadedReferencesPath = "";

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    var box = await Hive.openBox('userData_${widget.userUid}');
    final userData = Map<String, dynamic>.from(box.get('userBackgroundChecks', defaultValue: {}));

    if (userData.isNotEmpty) {
      setState(() {
        _uploadedProofOfIdentityPath = userData['proofOfIdentity'] ?? null;
        _uploadedLicensePath = userData['licenseVerification'] ?? null;
        _uploadedCriminalBackgroundCheckPath = userData['criminalBackgroundCheck'] ?? null;
        _uploadedRightToWorkPath = userData['rightToWorkDocumentation'] ?? null;
        _uploadedReferencesPath = userData['references'] ?? null;
      });
    }
  }

  Future<String> _uploadFileToFirebase(String filePath, String storagePath) async {
    File file = File(filePath);
    try {
      final ref = FirebaseStorage.instance.ref().child(storagePath);
      await ref.putFile(file);
      return await ref.getDownloadURL();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to upload file: $e')),
      );
      return "";
    }
  }
  Future<void> _pickFile(Function(String) onFilePicked) async {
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
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('File size must not exceed 500KB.')),
        );
      }
    }
  }

  Future<void> _pickFileSave(Function(String) onFilePicked, String storagePath) async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'pdf'],
    );

    if (result != null && result.files.single.path != null) {
      File file = File(result.files.single.path!);
      int fileSize = await file.length();
      if (fileSize <= 500 * 1024) {
        String downloadUrl = await _uploadFileToFirebase(result.files.single.path!, storagePath);
        if (downloadUrl.isNotEmpty) {
          setState(() {
            onFilePicked(downloadUrl);
          });
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('File size must not exceed 500KB.')),
        );
      }
    }
  }

  void moveNext(BuildContext context) async {
    if (_formKey.currentState!.validate()) {
      String messageAlert = "";
      if (_uploadedProofOfIdentityPath.isNotEmpty &&
          _uploadedLicensePath.isNotEmpty &&
          _uploadedCriminalBackgroundCheckPath.isNotEmpty &&
          _uploadedRightToWorkPath.isNotEmpty &&
          _uploadedReferencesPath.isNotEmpty) {
        var box = await Hive.openBox('userData_${widget.userUid}');

        Map<String, dynamic> userData = {
          "proofOfIdentity": _uploadedProofOfIdentityPath,
          "licenseVerification": _uploadedLicensePath,
          "criminalBackgroundCheck": _uploadedCriminalBackgroundCheckPath,
          "rightToWorkDocumentation": _uploadedRightToWorkPath,
          "references": _uploadedReferencesPath,
        };

        await box.put('userBackgroundChecks', userData);

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => HealthVaccinationRecordsPage(userUid: widget.userUid),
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
              style: TextStyle(fontSize: 16, color: Colors.black87),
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
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Caregiver Background Checks'),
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
                const Text("Step 4 of 7",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                const Text("Provide necessary legal documentation for verification purposes.",
                  style: TextStyle(fontSize: 14),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Proof of Identity:',
                  style: TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: () => _pickFile((path) => _uploadedProofOfIdentityPath = path),//_pickFile((path) => _uploadedProofOfIdentityPath = path, "proof_of_identity"),
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.black),
                      borderRadius: BorderRadius.circular(8),
                      color: Colors.white38,
                    ),
                    padding: EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Icon(Icons.attach_file, color: Colors.blue),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _uploadedProofOfIdentityPath.isNotEmpty
                                ? 'Uploaded File: ${_uploadedProofOfIdentityPath.split('/').last}'
                                : 'Tap to upload Proof of Identity (JPG, PDF, max 500KB)',
                            style: TextStyle(fontSize: 16),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 16),
                const Text(
                  'License Verification:',
                  style: TextStyle(fontSize: 16),
                ),
                SizedBox(height: 8),
                GestureDetector(
                  onTap: () => _pickFile((path) => _uploadedLicensePath = path), // _pickFile((path) => _uploadedLicensePath = path, "license_verification"),
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.black),
                      borderRadius: BorderRadius.circular(8),
                      color: Colors.white38,
                    ),
                    padding: EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Icon(Icons.attach_file, color: Colors.blue),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _uploadedLicensePath.isNotEmpty
                                ? 'Uploaded File: ${_uploadedLicensePath.split('/').last}'
                                : 'Tap to upload License Verification (JPG, PDF, max 500KB)',
                            style: TextStyle(fontSize: 16),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 16),
                const Text(
                  'Criminal Background Check:',
                  style: TextStyle(fontSize: 16),
                ),
                SizedBox(height: 8),
                GestureDetector(
                  onTap: () => _pickFile((path) => _uploadedCriminalBackgroundCheckPath = path), //_pickFile((path) => _uploadedCriminalBackgroundCheckPath = path, "criminal_background_check"),
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.black),
                      borderRadius: BorderRadius.circular(8),
                      color: Colors.white38,
                    ),
                    padding: EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Icon(Icons.attach_file, color: Colors.blue),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _uploadedCriminalBackgroundCheckPath.isNotEmpty
                                ? 'Uploaded File: ${_uploadedCriminalBackgroundCheckPath.split('/').last}'
                                : 'Tap to upload Criminal Background Check (JPG, PDF, max 500KB)',
                            style: TextStyle(fontSize: 16),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 16),
                const Text(
                  'Right to Work Documentation:',
                  style: TextStyle(fontSize: 16),
                ),
                SizedBox(height: 8),
                GestureDetector(
                  onTap: () =>  _pickFile((path) => _uploadedRightToWorkPath = path), //_pickFile((path) => _uploadedRightToWorkPath = path, "right_to_work"),
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.black),
                      borderRadius: BorderRadius.circular(8),
                      color: Colors.white38,
                    ),
                    padding: EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Icon(Icons.attach_file, color: Colors.blue),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _uploadedRightToWorkPath.isNotEmpty
                                ? 'Uploaded File: ${_uploadedRightToWorkPath.split('/').last}'
                                : 'Tap to upload Right to Work Documentation (JPG, PDF, max 500KB)',
                            style: TextStyle(fontSize: 16),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 16),
                const Text(
                  'References:',
                  style: TextStyle(fontSize: 16),
                ),
                SizedBox(height: 8),
                GestureDetector(
                  onTap: () => _pickFile((path) => _uploadedReferencesPath = path),//_pickFile((path) => _uploadedReferencesPath = path, "references"),
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.black),
                      borderRadius: BorderRadius.circular(8),
                      color: Colors.white38,
                    ),
                    padding: EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Icon(Icons.attach_file, color: Colors.blue),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _uploadedReferencesPath.isNotEmpty
                                ? 'Uploaded File: ${_uploadedReferencesPath.split('/').last}'
                                : 'Tap to upload References (JPG, PDF, max 500KB)',
                            style: TextStyle(fontSize: 16),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 16),
                MyButton(
                  btnName: "Next",
                  click: () => moveNext(context),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
