import 'dart:io';
import 'package:caremate/Widget/buttons.dart';
import 'package:caremate/caregiver_info/banking_details.dart';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:file_picker/file_picker.dart';

class HealthVaccinationRecordsPage extends StatefulWidget {
  final String userUid;
  const HealthVaccinationRecordsPage({super.key, required this.userUid});

  @override
  State<HealthVaccinationRecordsPage> createState() => _HealthVaccinationRecordsPageState();
}

class _HealthVaccinationRecordsPageState extends State<HealthVaccinationRecordsPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _vaccinationStatusController = TextEditingController();

  String _uploadedFilePath = "";

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    var box = await Hive.openBox('userData_${widget.userUid}');
    final userData = Map<String, dynamic>.from(box.get('healthVaccinationRecords', defaultValue: {}));

    if (userData.isNotEmpty) {
      setState(() {
        _vaccinationStatusController.text = userData['vaccinationStatus'] ?? '';
        _uploadedFilePath = userData['uploadedFilePath'] ?? null;
      });
    }
  }

  Future<void> _pickFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'pdf'],
    );

    if (result != null && result.files.single.path != null) {
      File file = File(result.files.single.path!);
      int fileSize = await file.length();
      if (fileSize <= 500 * 1024) {
        setState(() {
          _uploadedFilePath = result.files.single.path!;
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('File size must not exceed 500KB.')),
        );
      }
    }
  }

  void _submitForm() async {
    if (_formKey.currentState!.validate()) {
      var box = await Hive.openBox('userData_${widget.userUid}');
      Map<String, dynamic> healthData = {
        "uploadedFilePath": _uploadedFilePath,
        "vaccinationStatus": _vaccinationStatusController.text.trim(),
      };

      await box.put('healthVaccinationRecords', healthData);

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => BankingDetailsPage(userUid: widget.userUid),
        ),
      );
      /*ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data saved successfully.')),
      );*/
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Health Records'),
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
                const Text("Step 5 of 7", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(
                  height: 10,
                ),
                const Text("Choose vaccination status and Upload a medical history if available.",
                  style: TextStyle(fontSize: 14),
                ),
                const SizedBox(height: 20),

                const Text('Medical History (optional):', style: TextStyle(fontSize: 16)),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: _pickFile,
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
                                : 'Tap to upload a medical history file (JPG, PDF, max 500KB)',
                            style: const TextStyle(fontSize: 16),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),
                const Text('Are you vaccinated?:', style: TextStyle(fontSize: 16)),
                const SizedBox(height: 8),
                DropdownMenu(
                  controller: _vaccinationStatusController,
                  textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                  width: MediaQuery.of(context).size.width - 30,
                  initialSelection: "Yes",
                  dropdownMenuEntries: const [
                    DropdownMenuEntry(value: "Yes", label: 'Yes'),
                    DropdownMenuEntry(value: "No", label: 'No'),
                  ],

                  onSelected: (value) {},
                ),
                const SizedBox(height: 20),
                MyButton(
                  btnName: "Next",
                  click: _submitForm,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
