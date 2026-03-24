import 'dart:io';

import 'package:caremate/auth/auth_service.dart';
import 'package:caremate/caregiver_info/_responsive_form.dart';
import 'package:caremate/caregiver_info/caregiver_info_success.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive/hive.dart';
import 'package:image_picker/image_picker.dart';

class OtherInfoPage extends StatefulWidget {
  final String userUid;
  const OtherInfoPage({super.key, required this.userUid});

  @override
  State<OtherInfoPage> createState() => _OtherInfoPageState();
}

class _OtherInfoPageState extends State<OtherInfoPage> {
  final _formKey = GlobalKey<FormState>();
  final AuthService _authService = AuthService();
  final _emergencyContactNameController = TextEditingController();
  final _emergencyContactAddressController = TextEditingController();
  final _emergencyContactNumberController = TextEditingController();

  final List<String> _languageOptions = const [
    'English',
    'French',
    'Arabic',
    'Spanish',
    'Portuguese',
    'Swahili',
    'German',
    'Italian',
    'Hindi',
    'Mandarin Chinese',
    'Yoruba',
    'Igbo',
    'Hausa',
  ];

  List<String> _selectedLanguages = [];
  bool _hasProfessionalLiabilityInsurance = false;
  String? _uploadedFileName;
  bool _agreedToTerms = false;
  bool _isLoading = false;
  bool _isLoadingData = true;
  String? _selfiePath;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  @override
  void dispose() {
    _emergencyContactNameController.dispose();
    _emergencyContactAddressController.dispose();
    _emergencyContactNumberController.dispose();
    super.dispose();
  }

  Future<void> _loadUserData() async {
    final box = await Hive.openBox('userData_${widget.userUid}');
    final userData = Map<String, dynamic>.from(
      box.get('otherInfoData', defaultValue: <String, dynamic>{}),
    );

    if (!mounted) return;

    final savedLanguages = (userData['languagesSpoken'] ?? '').toString();

    setState(() {
      _selectedLanguages = savedLanguages
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();

      _emergencyContactNameController.text =
          (userData['emergencyContactName'] ?? '').toString();
      _emergencyContactAddressController.text =
          (userData['emergencyContactAddress'] ?? '').toString();
      _emergencyContactNumberController.text =
          (userData['emergencyContactNumber'] ?? '').toString();

      _hasProfessionalLiabilityInsurance =
          userData['hasProfessionalLiabilityInsurance'].toString() == 'true';

      final uploaded = (userData['uploadedFileName'] ?? '').toString();
      _uploadedFileName = uploaded.isEmpty ? null : uploaded;

      _agreedToTerms = userData['agreedToTerms'].toString() == 'true';
      _selfiePath = (userData['selfiePath'] ?? '').toString().isEmpty
          ? null
          : userData['selfiePath'].toString();

      _isLoadingData = false;
    });
  }

  Future<void> _pickInsuranceFile() async {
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
    setState(() => _uploadedFileName = file.path);
  }

  Future<void> _takeSelfie() async {
    final picker = ImagePicker();
    final photo = await picker.pickImage(
      source: ImageSource.camera,
      preferredCameraDevice: CameraDevice.front,
      maxWidth: 1000,
    );

    if (photo == null) return;

    if (!mounted) return;
    setState(() => _selfiePath = photo.path);
  }

  Future<String> _uploadFileAndGetUrl({
    required File file,
    required String userId,
    required String fieldName,
  }) async {
    final storageRef = FirebaseStorage.instance
        .ref()
        .child('uploads/$userId/$fieldName/${file.uri.pathSegments.last}');
    final snapshot = await storageRef.putFile(file);
    return snapshot.ref.getDownloadURL();
  }

  Future<void> _saveUserDataToFirestore() async {
    final senderId = _authService.getCurrentUser()!.uid;
    final box = await Hive.openBox('userData_${widget.userUid}');

    final fileKeys = [
      ['userProfessional', 'qualificationFilePath'],
      ['userProfessional', 'uploadedFilePath'],
      ['userBackgroundChecks', 'proofOfIdentity'],
      ['userBackgroundChecks', 'licenseVerification'],
      ['userBackgroundChecks', 'criminalBackgroundCheck'],
      ['userBackgroundChecks', 'rightToWorkDocumentation'],
      ['userBackgroundChecks', 'references'],
      ['healthVaccinationRecords', 'uploadedFilePath'],
      ['otherInfoData', 'uploadedFileName'],
      ['otherInfoData', 'selfiePath'],
    ];

    Map<String, dynamic> allUserData = Map<String, dynamic>.from(box.toMap());

    for (final key in fileKeys) {
      final category = key[0];
      final field = key[1];

      if (allUserData[category] is Map) {
        final categoryData = Map<String, dynamic>.from(allUserData[category]);
        final filePath = (categoryData[field] ?? '').toString();

        if (filePath.isNotEmpty && !filePath.startsWith('http')) {
          final file = File(filePath);
          if (file.existsSync()) {
            try {
              final url = await _uploadFileAndGetUrl(
                file: file,
                userId: senderId,
                fieldName: field,
              );
              categoryData[field] = url;
              allUserData[category] = categoryData;
            } catch (_) {}
          }
        }
      }
    }

    final caregiverDoc =
    FirebaseFirestore.instance.collection('caregiver-info').doc(senderId);
    await caregiverDoc.set(allUserData, SetOptions(merge: true));

    if (allUserData['otherInfoData'] is Map) {
      final other = Map<String, dynamic>.from(allUserData['otherInfoData']);
      final profileImageUrl = (other['selfiePath'] ?? '').toString();

      if (profileImageUrl.startsWith('http')) {
        await FirebaseFirestore.instance.collection('Users').doc(senderId).set(
          {'profileImageUrl': profileImageUrl},
          SetOptions(merge: true),
        );
      }
    }
  }

  Future<void> saveOtherInfoData() async {
    final form = _formKey.currentState;
    if (form == null) {
      showAppMessage(context, 'Form is not ready.', error: true);
      return;
    }

    if (!form.validate()) return;

    if (_selectedLanguages.isEmpty) {
      showAppMessage(
        context,
        'Please select at least one language.',
        error: true,
      );
      return;
    }

    if (_hasProfessionalLiabilityInsurance &&
        (_uploadedFileName == null || _uploadedFileName!.isEmpty)) {
      showAppMessage(
        context,
        'Please upload the liability insurance file.',
        error: true,
      );
      return;
    }

    if (_selfiePath == null || _selfiePath!.isEmpty) {
      showAppMessage(
        context,
        'Please take a selfie before submitting.',
        error: true,
      );
      return;
    }

    if (!_agreedToTerms) {
      showAppMessage(
        context,
        'You must agree to the terms and conditions.',
        error: true,
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final box = await Hive.openBox('userData_${widget.userUid}');
      await box.put('otherInfoData', <String, dynamic>{
        'languagesSpoken': _selectedLanguages.join(', '),
        'emergencyContactName': _emergencyContactNameController.text.trim(),
        'emergencyContactAddress':
        _emergencyContactAddressController.text.trim(),
        'emergencyContactNumber':
        _emergencyContactNumberController.text.trim(),
        'hasProfessionalLiabilityInsurance':
        _hasProfessionalLiabilityInsurance.toString(),
        'uploadedFileName': _uploadedFileName ?? '',
        'agreedToTerms': _agreedToTerms.toString(),
        'rating': 0,
        'reviews': 0,
        'selfiePath': _selfiePath,
      });

      await box.put('checks', {
        'background': '0',
        'vehicle': '0',
        'first_aid': '0',
        'cpr': '0',
      });
      await box.put('userCare', {'count': '0'});
      await box.put('active', false);
      await box.put('completed', true);

      await _saveUserDataToFirestore();

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const SuccessPage()),
            (route) => false,
      );
    } catch (_) {
      if (!mounted) return;
      showAppMessage(
        context,
        'Failed to save caregiver information. Please try again.',
        error: true,
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  String? _validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return 'Please provide $fieldName';
    }
    return null;
  }

  String? _validatePhone(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'Please provide an emergency contact number';
    }
    if (text.length < 10) {
      return 'Emergency contact number must be at least 10 digits';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF53C4FE);

    return ResponsiveFormScaffold(
      title: 'Final details',
      step: 8,
      totalSteps: 8,
      subtitle:
      'Complete your profile with emergency contact, language preferences, insurance and identity verification.',
      isLoading: _isLoading || _isLoadingData,
      children: [
        Theme(
          data: Theme.of(context).copyWith(
            checkboxTheme: CheckboxThemeData(
              fillColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return primaryColor;
                }
                return Colors.white;
              }),
              checkColor: WidgetStateProperty.all(Colors.black),
              side: const BorderSide(color: Colors.black54, width: 1.4),
            ),
            chipTheme: Theme.of(context).chipTheme.copyWith(
              backgroundColor: Colors.white,
              selectedColor: primaryColor.withOpacity(0.16),
              disabledColor: Colors.grey.shade200,
              labelStyle: const TextStyle(color: Colors.black),
              secondaryLabelStyle: const TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.w600,
              ),
              side: const BorderSide(color: Color(0xFFD1D5DB)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
            ),
            switchTheme: SwitchThemeData(
              thumbColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return primaryColor;
                }
                return Colors.white;
              }),
              trackColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return primaryColor.withOpacity(0.45);
                }
                return Colors.grey.shade300;
              }),
            ),
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                sectionTitle(
                  'Languages',
                  subtitle:
                  'Choose all languages you can use while caring for clients.',
                  icon: Icons.translate_rounded,
                ),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: _languageOptions.map((language) {
                    final isSelected = _selectedLanguages.contains(language);

                    return FilterChip(
                      label: Text(
                        language,
                        style: TextStyle(
                          color: Colors.black,
                          fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w500,
                        ),
                      ),
                      showCheckmark: true,
                      checkmarkColor: Colors.black,
                      selected: isSelected,
                      backgroundColor: Colors.white,
                      selectedColor: primaryColor.withOpacity(0.16),
                      side: BorderSide(
                        color: isSelected
                            ? primaryColor
                            : const Color(0xFFD1D5DB),
                      ),
                      onSelected: (selected) {
                        setState(() {
                          if (selected) {
                            _selectedLanguages.add(language);
                          } else {
                            _selectedLanguages.remove(language);
                          }
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),
                sectionTitle(
                  'Emergency contact',
                  subtitle:
                  'Provide someone we can reach in case of emergency.',
                  icon: Icons.emergency_share_outlined,
                ),
                TextFormField(
                  controller: _emergencyContactNameController,
                  decoration: appInputDecoration(
                    context,
                    'Emergency contact name',
                    prefixIcon: const Icon(Icons.person_outline_rounded),
                  ),
                  validator: (value) =>
                      _validateRequired(value, 'an emergency contact name'),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _emergencyContactAddressController,
                  maxLines: 2,
                  decoration: appInputDecoration(
                    context,
                    'Emergency contact address',
                    prefixIcon: const Icon(Icons.home_work_outlined),
                  ),
                  validator: (value) =>
                      _validateRequired(value, 'an emergency contact address'),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _emergencyContactNumberController,
                  keyboardType: TextInputType.phone,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(15),
                  ],
                  decoration: appInputDecoration(
                    context,
                    'Emergency contact number',
                    prefixIcon: const Icon(Icons.phone_callback_outlined),
                  ),
                  validator: _validatePhone,
                ),
                const SizedBox(height: 20),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  value: _hasProfessionalLiabilityInsurance,
                  onChanged: (value) => setState(
                        () => _hasProfessionalLiabilityInsurance = value,
                  ),
                  title: const Text(
                    'Professional liability insurance',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: Colors.black,
                    ),
                  ),
                  subtitle: const Text(
                    'Turn this on and upload the document if you already have coverage.',
                    style: TextStyle(color: Colors.black87),
                  ),
                ),
                if (_hasProfessionalLiabilityInsurance) ...[
                  const SizedBox(height: 12),
                  FileUploadTile(
                    title: 'Insurance document',
                    filePath: _uploadedFileName,
                    helper: 'Upload your insurance proof.',
                    onTap: _pickInsuranceFile,
                    required: true,
                  ),
                ],
                const SizedBox(height: 24),
                sectionTitle(
                  'Identity verification selfie',
                  subtitle: 'Take a clear selfie using the front camera.',
                  icon: Icons.camera_front_outlined,
                ),
                Center(
                  child: InkWell(
                    onTap: _takeSelfie,
                    borderRadius: BorderRadius.circular(24),
                    child: SizedBox(
                      width: 200,
                      height: 240,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: _selfiePath == null
                            ? DottedBorder(
                          borderType: BorderType.RRect,
                          radius: const Radius.circular(24),
                          dashPattern: const [8, 4],
                          color: Colors.grey.shade400,
                          child: Container(
                            color: Colors.white,
                            child: const Center(
                              child: Column(
                                mainAxisAlignment:
                                MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.camera_alt_outlined,
                                    size: 42,
                                    color: primaryColor,
                                  ),
                                  SizedBox(height: 12),
                                  Text(
                                    'Tap to take\na verification selfie',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                            : Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.file(
                              File(_selfiePath!),
                              fit: BoxFit.cover,
                            ),
                            Container(
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.transparent,
                                    Colors.black54,
                                  ],
                                ),
                              ),
                            ),
                            const Align(
                              alignment: Alignment.bottomCenter,
                              child: Padding(
                                padding: EdgeInsets.all(12),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.cached_rounded,
                                      color: Colors.white,
                                      size: 16,
                                    ),
                                    SizedBox(width: 6),
                                    Text(
                                      'Tap to retake',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  activeColor: primaryColor,
                  checkColor: Colors.black,
                  side: const BorderSide(color: Colors.black54, width: 1.4),
                  checkboxShape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                  value: _agreedToTerms,
                  onChanged: (value) =>
                      setState(() => _agreedToTerms = value ?? false),
                  title: const Text(
                    'I agree to the Terms and Conditions, Privacy Policies, and Code of Conduct.',
                    style: TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                AppPrimaryButton(
                  text: 'Submit caregiver profile',
                  onPressed: _isLoading ? null : saveOtherInfoData,
                  isLoading: _isLoading,
                  icon: Icons.check_circle_outline_rounded,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}