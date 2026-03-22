import 'package:caremate/Widget/buttons.dart';
import 'package:caremate/Widget/pageview.dart';
import 'package:caremate/Widget/textfields.dart';
import 'package:caremate/auth/auth_service.dart';
import 'package:caremate/Widget/multipleSelect.dart';
import 'package:caremate/caregiver_info/caregiver_info_success.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart'; // Add this
import 'package:dotted_border/dotted_border.dart'; // Add this import

class OtherInfoPage extends StatefulWidget {
  final String userUid;
  const OtherInfoPage({super.key, required this.userUid});

  @override
  State<OtherInfoPage> createState() => _OtherInfoPageState();
}

class _OtherInfoPageState extends State<OtherInfoPage> {
  final _formKey = GlobalKey<FormState>();
  final AuthService _authService = AuthService();

  final TextEditingController _languagesSpokenController =
      TextEditingController();
  final TextEditingController _emergencyContactNameController =
      TextEditingController();
  final TextEditingController _emergencyContactAddressController =
      TextEditingController();
  final TextEditingController _emergencyContactNumberController =
      TextEditingController();
  final List<Map<String, String>> languageOptions = [
    {'value': 'English', 'label': 'English'},
    {'value': 'Mandarin Chinese', 'label': 'Mandarin Chinese'},
    {'value': 'Hindi', 'label': 'Hindi'},
    {'value': 'Spanish', 'label': 'Spanish'},
    {'value': 'French', 'label': 'French'},
    {'value': 'Arabic', 'label': 'Arabic'},
    {'value': 'Bengali', 'label': 'Bengali'},
    {'value': 'Portuguese', 'label': 'Portuguese'},
    {'value': 'Russian', 'label': 'Russian'},
    {'value': 'Japanese', 'label': 'Japanese'},
    {'value': 'German', 'label': 'German'},
    {'value': 'Korean', 'label': 'Korean'},
    {'value': 'Vietnamese', 'label': 'Vietnamese'},
    {'value': 'Italian', 'label': 'Italian'},
    {'value': 'Persian', 'label': 'Persian'},
    {'value': 'Urdu', 'label': 'Urdu'},
    {'value': 'Turkish', 'label': 'Turkish'},
    {'value': 'Tamil', 'label': 'Tamil'},
    {'value': 'Telugu', 'label': 'Telugu'},
    {'value': 'Marathi', 'label': 'Marathi'},
    {'value': 'Swahili', 'label': 'Swahili'},
    {'value': 'Malay', 'label': 'Malay'},
    {'value': 'Thai', 'label': 'Thai'},
    {'value': 'Dutch', 'label': 'Dutch'},
    {'value': 'Polish', 'label': 'Polish'},
  ];
  String allSelected = "";

  bool _hasProfessionalLiabilityInsurance = false;
  String? _uploadedFileName;
  bool _agreedToTerms = false;
  bool _isLoading = false;
  bool _isLoadingData = true;
  String? _selfiePath; // To store the local path of the selfie
  @override
  void dispose() {
    _languagesSpokenController.dispose();
    _emergencyContactNameController.dispose();
    _emergencyContactAddressController.dispose();
    _emergencyContactNumberController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    var box = await Hive.openBox('userData_${widget.userUid}');
    final userData =
        Map<String, dynamic>.from(box.get('otherInfoData', defaultValue: {}));

    if (userData.isNotEmpty) {
      setState(() {
        _languagesSpokenController.text = userData['languagesSpoken'] ?? '';
        _emergencyContactNameController.text =
            userData['emergencyContactName'] ?? '';
        _emergencyContactAddressController.text =
            userData['emergencyContactAddress'] ?? '';
        _emergencyContactNumberController.text =
            userData['emergencyContactNumber'] ?? '';
        _hasProfessionalLiabilityInsurance =
            userData['hasProfessionalLiabilityInsurance'] == 'true';
        _uploadedFileName = userData['uploadedFileName'] ?? '';
        allSelected = userData['languagesSpoken'];
        _isLoadingData = false;
      });
    } else {
      setState(() {
        _isLoadingData = false;
      });
    }
  }

  Future<String> _uploadFileAndGetUrl({
    required File file,
    required String userId,
    required String fieldName,
  }) async {
    final storageRef = FirebaseStorage.instance
        .ref()
        .child('uploads/$userId/$fieldName/${file.uri.pathSegments.last}');
    final uploadTask = storageRef.putFile(file);
    final snapshot = await uploadTask;
    return await snapshot.ref.getDownloadURL();
  }

  Future<void> saveUserDataToFirestore() async {
    setState(() {
      _isLoading = true; // Make sure loading stays true during massive uploads
    });

    final senderID = _authService.getCurrentUser()!.uid;
    final box = await Hive.openBox('userData_${widget.userUid}');

    // 1. Define all file keys (ADDED SELFIE HERE)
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
      ['otherInfoData', 'selfiePath'], // Selfie will now upload
    ];

    // Read all user data from Hive
    Map<String, dynamic> allUserData = Map<String, dynamic>.from(box.toMap());

    // 2. Loop through each key, upload, and update the nested map directly
    for (final key in fileKeys) {
      String category = key[0]; // e.g., 'userBackgroundChecks'
      String field = key[1];    // e.g., 'proofOfIdentity'

      // Check if the category exists in our Hive data
      if (allUserData.containsKey(category) && allUserData[category] is Map) {

        // Extract the nested map so we can modify it safely
        Map<String, dynamic> categoryData = Map<String, dynamic>.from(allUserData[category]);
        String filePath = categoryData[field] ?? "";

        // Only upload if the path isn't empty AND isn't already a web URL
        if (filePath.isNotEmpty && !filePath.startsWith('http')) {
          File file = File(filePath);

          if (file.existsSync()) {
            try {
              // Upload to Firebase Storage
              final url = await _uploadFileAndGetUrl(
                file: file,
                userId: senderID,
                fieldName: field, // Use field name for the storage folder
              );

              // Update the exact nested field with the Cloud URL
              categoryData[field] = url;

              // Put the updated category map back into the main map
              allUserData[category] = categoryData;

            } catch (e) {
              print('Error uploading $category -> $field: $e');
            }
          }
        }
      }
    }

    // 3. Write the fully updated Map to Firestore
    try {
      // A. Save everything to the caregiver-info collection
      final userDoc = FirebaseFirestore.instance.collection('caregiver-info').doc(senderID);
      await userDoc.set(allUserData, SetOptions(merge: true));

      // B. Update the profile image in the main 'Users' collection
      if (allUserData.containsKey('otherInfoData') &&
          allUserData['otherInfoData']['selfiePath'] != null) {

        String finalSelfieUrl = allUserData['otherInfoData']['selfiePath'];

        // Ensure it's a valid web URL before saving it to the profile
        if (finalSelfieUrl.startsWith('http')) {
          await FirebaseFirestore.instance.collection('Users').doc(senderID).update({
            'profileImageUrl': finalSelfieUrl,
          });
        }
      }

      // C. Navigate away on success
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const SuccessPage()),
              (route) => false,
        );
      }
    } catch (e) {
      print("Error uploading data to Firestore: $e");
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to save to database. Please try again.')),
        );
      }
    }
  }

  Future<void> _takeSelfie() async {
    final ImagePicker picker = ImagePicker();
    // Capture a photo
    final XFile? photo = await picker.pickImage(
      source: ImageSource.camera,
      preferredCameraDevice: CameraDevice.front, // Target front camera
      maxWidth: 1000, // Optional: Resize to save storage/bandwidth
    );

    if (photo != null) {
      setState(() {
        _selfiePath = photo.path;
      });
    }
  }

  Future<void> saveOtherInfoData(context) async {
    if (_formKey.currentState!.validate()) {
      if (_hasProfessionalLiabilityInsurance && _uploadedFileName == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text(
                  'Please upload the Professional Liability Insurance file.')),
        );
        return;
      }

      if (_selfiePath == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Please take a selfie before submitting.')),
        );
        return;
      }

      if (!_agreedToTerms) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'You must agree to the terms and conditions.',
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white70),
            ),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      setState(() {
        _isLoading = true; // start loader
      });

      try {
        var box = await Hive.openBox('userData_${widget.userUid}');

        // ONE SINGLE MAP with all data, including selfiePath!
        Map<String, dynamic> otherInfoData = {
          "languagesSpoken": _languagesSpokenController.text.trim(),
          "emergencyContactName": _emergencyContactNameController.text.trim(),
          "emergencyContactAddress": _emergencyContactAddressController.text.trim(),
          "emergencyContactNumber": _emergencyContactNumberController.text.trim(),
          "hasProfessionalLiabilityInsurance": _hasProfessionalLiabilityInsurance.toString(),
          "uploadedFileName": _uploadedFileName ?? '',
          "agreedToTerms": _agreedToTerms.toString(),
          "rating": 0,
          "reviews": 0,
          "selfiePath": _selfiePath, // RIGHT HERE
        };

        await box.put('otherInfoData', otherInfoData);
        await box.put('checks',
            {"background": "0", "vehicle": "0", "first_aid": "0", "cpr": "0"});
        await box.put('userCare', {"count": "0"});
        await box.put('active', false);
        await box.put('completed', true);

        await saveUserDataToFirestore();

      } catch (e) {
        print("Error saving to Hive: $e");
      } finally {
        if (mounted) {
          setState(() {
            _isLoading = false; // stop loader
          });
        }
      }
    }
  }

  Future<void> _pickFile(Function(String) onFilePicked) async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'png', 'pdf'],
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
          const SnackBar(content: Text('File size must not exceed 500KB.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoadingData) {
      return const Scaffold(
        body: Center(
            child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
        )),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('Other Information'),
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
                  "Step 7 of 7",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                const Text(
                  "Provide additional contact and list language(s) spoken separated by a comma.",
                  style: TextStyle(fontSize: 14),
                ),
                const SizedBox(height: 20),
                MultiSelectDropdown(
                    options: languageOptions,
                    selectOption: "Select Languages",
                    textController: _languagesSpokenController,
                    allSelected: allSelected),
                const SizedBox(height: 16),
                MyTextCustomField(
                  controller: _emergencyContactNameController,
                  click: () {},
                  labelText: 'Emergency Contact Name',
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please provide an emergency contact name.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                MyTextCustomField(
                  controller: _emergencyContactAddressController,
                  click: () {},
                  labelText: 'Emergency Contact Address',
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please provide an emergency contact address.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                MyTextCustomField(
                  controller: _emergencyContactNumberController,
                  click: () {},
                  labelText: 'Emergency Contact Number',
                  keyboardtype: TextInputType.phone,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please provide an emergency contact number.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Checkbox(
                      value: _hasProfessionalLiabilityInsurance,
                      onChanged: (value) {
                        setState(() {
                          _hasProfessionalLiabilityInsurance = value!;
                        });
                      },
                      activeColor: _hasProfessionalLiabilityInsurance
                          ? Colors.lightBlue
                          : Colors.grey,
                      checkColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(5.0),
                        side: BorderSide(
                          color: _hasProfessionalLiabilityInsurance
                              ? Colors.lightBlue
                              : Colors.grey,
                        ),
                      ),
                    ),
                    const Expanded(
                        child: Text(
                      "Do you have Professional Liability Insurance?",
                      softWrap: true,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    )),
                  ],
                ),
                if (_hasProfessionalLiabilityInsurance) ...[
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: () => _pickFile((path) => _uploadedFileName = path),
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
                              _uploadedFileName != null
                                  ? 'Selected File: ${_uploadedFileName!.split('/').last}'
                                  : 'Tap to upload Proof of Identity (JPG, PDF, max 500KB)',
                              style: const TextStyle(fontSize: 16),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                Row(
                  children: [
                    Checkbox(
                      value: _agreedToTerms,
                      onChanged: (value) {
                        setState(() {
                          _agreedToTerms = value!;
                        });
                      },
                      activeColor:
                          _agreedToTerms ? Colors.lightBlue : Colors.grey,
                      checkColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(5.0),
                        side: BorderSide(
                          color:
                              _agreedToTerms ? Colors.lightBlue : Colors.grey,
                        ),
                      ),
                    ),
                    const Expanded(
                      child: Text(
                        "I agree to the Terms and Conditions, Privacy Policies, and Code of Conduct.",
                        softWrap: true,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24), // Increased spacing
                const Text("Identity Verification",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
                const SizedBox(height: 12),

                GestureDetector(
                  onTap: _takeSelfie,
                  child: Center(
                    child: Container(
                      width: 160, // Specific width for a balanced portrait look
                      height: 200, // Specific height
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20), // Significant rounding
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05), // Soft shadow
                            spreadRadius: 2,
                            blurRadius: 10,
                            offset: const Offset(0, 4), // shadow direction: bottom
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20), // Must match container rounding
                        child: _selfiePath == null
                        // STATE 1: Empty Placeholder with Dotted Border
                            ? DottedBorder(
                          borderType: BorderType.RRect,
                          radius: const Radius.circular(20),
                          dashPattern: const [8, 4], // Dotted line style
                          color: Colors.grey[400]!,
                          strokeWidth: 2,
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.blue.withOpacity(0.1),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.camera_front_rounded, // Better icon
                                      size: 36, color: Colors.blue),
                                ),
                                const SizedBox(height: 12),
                                const Text("Take a Required\nVerification Selfie", // Clearer text
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.black54)),
                              ],
                            ),
                          ),
                        )
                        // STATE 2: Image Captured with Soft Overlay
                            : Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.file(File(_selfiePath!), fit: BoxFit.cover),
                            // Dark gradient overlay near the bottom only
                            Positioned.fill(
                              child: Container(
                                decoration: const BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [Colors.transparent, Colors.black54],
                                    stops: [0.6, 1.0], // Starts getting dark later
                                  ),
                                ),
                              ),
                            ),
                            // "Retake" label at bottom
                            const Align(
                              alignment: Alignment.bottomCenter,
                              child: Padding(
                                padding: EdgeInsets.all(12.0),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.cached_rounded, color: Colors.white, size: 16),
                                    SizedBox(width: 4),
                                    Text("Tap to Retake",
                                        style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold)),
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
                const SizedBox(height: 16),
                MyButton(
                  btnName: "Submit",
                  isLoading: _isLoading,
                  click: () => saveOtherInfoData(context),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
