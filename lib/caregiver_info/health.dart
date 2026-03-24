import 'dart:io';

import 'package:caremate/caregiver_info/_responsive_form.dart';
import 'package:caremate/caregiver_info/banking_details.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

class HealthVaccinationRecordsPage extends StatefulWidget {
  final String userUid;
  const HealthVaccinationRecordsPage({super.key, required this.userUid});

  @override
  State<HealthVaccinationRecordsPage> createState() =>
      _HealthVaccinationRecordsPageState();
}

class _HealthVaccinationRecordsPageState
    extends State<HealthVaccinationRecordsPage> {
  final _formKey = GlobalKey<FormState>();
  final _vaccinationStatusController = TextEditingController();

  String _uploadedFilePath = '';
  bool _isLoading = true;
  bool _isSaving = false;

  final List<String> _vaccinationOptions = const ['Yes', 'No'];

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  @override
  void dispose() {
    _vaccinationStatusController.dispose();
    super.dispose();
  }

  Future<void> _loadUserData() async {
    final box = await Hive.openBox('userData_${widget.userUid}');
    final userData = Map<String, dynamic>.from(
      box.get(
        'healthVaccinationRecords',
        defaultValue: <String, dynamic>{},
      ),
    );

    if (!mounted) return;

    setState(() {
      _vaccinationStatusController.text =
          (userData['vaccinationStatus'] ?? '').toString();
      _uploadedFilePath = (userData['uploadedFilePath'] ?? '').toString();
      _isLoading = false;
    });
  }

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['jpg', 'jpeg', 'png', 'pdf'],
    );

    if (result == null || result.files.single.path == null) return;

    final file = File(result.files.single.path!);
    final fileSize = await file.length();

    if (fileSize > 500 * 1024) {
      if (!mounted) return;
      showAppMessage(
        context,
        'File size must not exceed 500KB.',
        error: true,
      );
      return;
    }

    if (!mounted) return;

    setState(() {
      _uploadedFilePath = file.path;
    });
  }

  Future<void> _submitForm() async {
    final form = _formKey.currentState;
    if (form == null) {
      showAppMessage(context, 'Form is not ready.', error: true);
      return;
    }

    if (!form.validate()) return;

    setState(() => _isSaving = true);

    try {
      final box = await Hive.openBox('userData_${widget.userUid}');
      await box.put('healthVaccinationRecords', <String, dynamic>{
        'uploadedFilePath': _uploadedFilePath,
        'vaccinationStatus': _vaccinationStatusController.text.trim(),
      });

      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => BankingDetailsPage(userUid: widget.userUid),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveFormScaffold(
      title: 'Health records',
      step: 5,
      totalSteps: 8,
      subtitle:
      'Share vaccination status and optionally attach a medical history file.',
      isLoading: _isLoading,
      children: [
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              sectionTitle(
                'Health & vaccination',
                subtitle:
                'A medical history document is optional, but your vaccination status is required.',
                icon: Icons.health_and_safety_outlined,
              ),
              FileUploadTile(
                title: 'Medical history',
                filePath: _uploadedFilePath,
                helper: 'Optional JPG, PNG or PDF document up to 500KB.',
                onTap: _pickFile,
              ),
              const SizedBox(height: 20),
              Theme(
                data: Theme.of(context).copyWith(
                  canvasColor: Colors.white,
                ),
                child: DropdownButtonFormField<String>(
                  value: _vaccinationStatusController.text.isEmpty
                      ? null
                      : _vaccinationStatusController.text,
                  isExpanded: true,
                  dropdownColor: Colors.white,
                  iconEnabledColor: Colors.black,
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                  decoration: appInputDecoration(
                    context,
                    'Vaccination status',
                    prefixIcon: const Icon(
                      Icons.vaccines_outlined,
                      color: Colors.black,
                    ),
                  ),
                  selectedItemBuilder: (context) {
                    return _vaccinationOptions.map((option) {
                      return Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          option,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      );
                    }).toList();
                  },
                  items: _vaccinationOptions.map((option) {
                    return DropdownMenuItem<String>(
                      value: option,
                      child: Text(
                        option,
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 14,
                        ),
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _vaccinationStatusController.text = value ?? '';
                    });
                  },
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please choose your vaccination status';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(height: 24),
              AppPrimaryButton(
                text: 'Save and continue',
                onPressed: _isSaving ? null : _submitForm,
                isLoading: _isSaving,
              ),
            ],
          ),
        ),
      ],
    );
  }
}