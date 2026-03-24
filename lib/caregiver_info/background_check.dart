import 'dart:io';

import 'package:caremate/caregiver_info/_responsive_form.dart';
import 'package:caremate/caregiver_info/health.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

class BackgroundChecksPage extends StatefulWidget {
  final String userUid;
  const BackgroundChecksPage({super.key, required this.userUid});

  @override
  State<BackgroundChecksPage> createState() => _BackgroundChecksPageState();
}

class _BackgroundChecksPageState extends State<BackgroundChecksPage> {
  final _formKey = GlobalKey<FormState>();

  String _uploadedProofOfIdentityPath = '';
  String _uploadedLicensePath = '';
  String _uploadedCriminalBackgroundCheckPath = '';
  String _uploadedRightToWorkPath = '';
  String _uploadedReferencesPath = '';

  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final box = await Hive.openBox('userData_${widget.userUid}');
    final userData = Map<String, dynamic>.from(
      box.get('userBackgroundChecks', defaultValue: <String, dynamic>{}),
    );

    if (!mounted) return;

    setState(() {
      _uploadedProofOfIdentityPath =
          (userData['proofOfIdentity'] ?? '').toString();
      _uploadedLicensePath =
          (userData['licenseVerification'] ?? '').toString();
      _uploadedCriminalBackgroundCheckPath =
          (userData['criminalBackgroundCheck'] ?? '').toString();
      _uploadedRightToWorkPath =
          (userData['rightToWorkDocumentation'] ?? '').toString();
      _uploadedReferencesPath = (userData['references'] ?? '').toString();
      _isLoading = false;
    });
  }

  Future<void> _pickFile({
    required void Function(String path) onSelected,
  }) async {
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
      onSelected(file.path);
    });
  }

  bool get _isComplete =>
      _uploadedProofOfIdentityPath.isNotEmpty &&
          _uploadedLicensePath.isNotEmpty &&
          _uploadedCriminalBackgroundCheckPath.isNotEmpty &&
          _uploadedRightToWorkPath.isNotEmpty &&
          _uploadedReferencesPath.isNotEmpty;

  Future<void> _moveNext() async {
    final form = _formKey.currentState;
    if (form == null) {
      showAppMessage(context, 'Form is not ready.', error: true);
      return;
    }

    if (!form.validate()) return;

    if (!_isComplete) {
      showAppMessage(
        context,
        'Please upload all required verification documents.',
        error: true,
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      final box = await Hive.openBox('userData_${widget.userUid}');
      await box.put('userBackgroundChecks', <String, dynamic>{
        'proofOfIdentity': _uploadedProofOfIdentityPath,
        'licenseVerification': _uploadedLicensePath,
        'criminalBackgroundCheck': _uploadedCriminalBackgroundCheckPath,
        'rightToWorkDocumentation': _uploadedRightToWorkPath,
        'references': _uploadedReferencesPath,
      });

      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => HealthVaccinationRecordsPage(
            userUid: widget.userUid,
          ),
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
      title: 'Background checks',
      step: 4,
      totalSteps: 8,
      subtitle:
      'Upload all required verification documents in a simpler, clearer layout.',
      isLoading: _isLoading,
      children: [
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              sectionTitle(
                'Verification documents',
                subtitle:
                'Each upload stays in your draft until final submission.',
                icon: Icons.verified_user_outlined,
              ),
              responsiveRow(
                context,
                [
                  FileUploadTile(
                    title: 'Proof of identity',
                    filePath: _uploadedProofOfIdentityPath,
                    helper:
                    'Passport, national ID or another accepted document.',
                    required: true,
                    onTap: () => _pickFile(
                      onSelected: (path) {
                        _uploadedProofOfIdentityPath = path;
                      },
                    ),
                  ),
                  FileUploadTile(
                    title: 'License verification',
                    filePath: _uploadedLicensePath,
                    helper:
                    'Professional license or certification record.',
                    required: true,
                    onTap: () => _pickFile(
                      onSelected: (path) {
                        _uploadedLicensePath = path;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              responsiveRow(
                context,
                [
                  FileUploadTile(
                    title: 'Criminal background check',
                    filePath: _uploadedCriminalBackgroundCheckPath,
                    helper: 'Recent background clearance document.',
                    required: true,
                    onTap: () => _pickFile(
                      onSelected: (path) {
                        _uploadedCriminalBackgroundCheckPath = path;
                      },
                    ),
                  ),
                  FileUploadTile(
                    title: 'Right to work documentation',
                    filePath: _uploadedRightToWorkPath,
                    helper:
                    'Any document confirming your work eligibility.',
                    required: true,
                    onTap: () => _pickFile(
                      onSelected: (path) {
                        _uploadedRightToWorkPath = path;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              FileUploadTile(
                title: 'References',
                filePath: _uploadedReferencesPath,
                helper: 'Reference letter or contacts document.',
                required: true,
                onTap: () => _pickFile(
                  onSelected: (path) {
                    _uploadedReferencesPath = path;
                  },
                ),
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