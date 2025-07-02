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

class OtherInfoPage extends StatefulWidget {
  final String userUid;
  const OtherInfoPage({
    super.key,
    required this.userUid
  });

  @override
  State<OtherInfoPage> createState() => _OtherInfoPageState();
}

class _OtherInfoPageState extends State<OtherInfoPage> {
  final _formKey = GlobalKey<FormState>();
  final AuthService _authService = AuthService();

  final TextEditingController _languagesSpokenController = TextEditingController();
  final TextEditingController _emergencyContactNameController = TextEditingController();
  final TextEditingController _emergencyContactAddressController = TextEditingController();
  final TextEditingController _emergencyContactNumberController = TextEditingController();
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
    final userData = Map<String, dynamic>.from(box.get('otherInfoData', defaultValue: {}));

    if (userData.isNotEmpty) {
      setState(() {
        _languagesSpokenController.text = userData['languagesSpoken'] ?? '';
        _emergencyContactNameController.text = userData['emergencyContactName'] ?? '';
        _emergencyContactAddressController.text = userData['emergencyContactAddress'] ?? '';
        _emergencyContactNumberController.text = userData['emergencyContactNumber'] ?? '';
        _hasProfessionalLiabilityInsurance = userData['hasProfessionalLiabilityInsurance'] == 'true';
        _uploadedFileName = userData['uploadedFileName'] ?? '';
        allSelected =userData['languagesSpoken'];
        _isLoadingData = false;

      });
    }else{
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
    final senderID = _authService.getCurrentUser()!.uid;
    final box = await Hive.openBox('userData_${widget.userUid}');

    // These are your Hive keys:
    final fileKeys = [
      ['userProfessional','qualificationFilePath'],
      ['userProfessional','uploadedFilePath'],
      ['userBackgroundChecks','proofOfIdentity'],
      ['userBackgroundChecks','licenseVerification'],
      ['userBackgroundChecks','criminalBackgroundCheck'],
      ['userBackgroundChecks','rightToWorkDocumentation'],
      ['userBackgroundChecks','references',],
      ['healthVaccinationRecords','uploadedFilePath'],
      ['otherInfoData','uploadedFileName']
    ];

    // Prepare a map to hold download URLs:
    final Map<String, String> uploadedUrls = {};

    // 1. Loop through each key, check for a path, upload, collect URL
    for (final key in fileKeys) {
      String filePath = "";
      final userData = Map<String, dynamic>.from(
          box.get(key[0], defaultValue: {}));

      if(userData != null){
        filePath = userData[key[1]] ?? "";
      }
      if (filePath != "" && filePath.isNotEmpty) {
        final file = File(filePath);
        try {
          String fieldName = key[1];
          final url = await _uploadFileAndGetUrl(
            file: file,
            userId: senderID,
            fieldName: fieldName,
          );
          uploadedUrls[fieldName] = url;
        } catch (e) {
          print('Error uploading $key: $e');
          // you may want to rethrow or handle partial failures
        }
      }
    }

    // 2. Read all other user data from Hive
    final allUserData = Map<String, dynamic>.from(box.toMap());

    // 3. Replace local file paths with the cloud URLs
    for (final entry in uploadedUrls.entries) {
      allUserData[entry.key] = entry.value;
    }

    // 4. Write to Firestore
    try {
      final userDoc = FirebaseFirestore.instance
          .collection('caregiver-info')
          .doc(senderID);

      // Use merge to avoid wiping other fields
      await userDoc.set(allUserData, SetOptions(merge: true));

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const SuccessPage()),
            (route) => false,
      );
    } catch (e) {
      print("Error uploading data to Firestore: $e");
      // show error to user if needed
    }
  }

  Future<void> saveOtherInfoData(context) async {
    if (_formKey.currentState!.validate()) {
      if (_hasProfessionalLiabilityInsurance && _uploadedFileName == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please upload the Professional Liability Insurance file.')),
        );
        return;
      }
      if (!_agreedToTerms) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'You must agree to the terms and conditions.',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white70),
            ),
            backgroundColor: Colors.red, // Set the background color to red
          ),
        );
        return;
      }
      setState(() {
        _isLoading = true; // start loader
      });
      try {
        var box = await Hive.openBox('userData_${widget.userUid}');

        Map<String, dynamic> otherInfoData = {
          "languagesSpoken": _languagesSpokenController.text.trim(),
          "emergencyContactName": _emergencyContactNameController.text.trim(),
          "emergencyContactAddress": _emergencyContactAddressController.text
              .trim(),
          "emergencyContactNumber": _emergencyContactNumberController.text
              .trim(),
          "hasProfessionalLiabilityInsurance": _hasProfessionalLiabilityInsurance
              .toString(),
          "uploadedFileName": _uploadedFileName ?? '',
          "agreedToTerms": _agreedToTerms.toString(),
          "rating": 0,
          "reviews": 0,
        };

        await box.put('otherInfoData', otherInfoData);
        await box.put('checks',
            {"background": "0", "vehicle": "0", "first_aid": "0", "cpr": "0"});
        await box.put('userCare', {"count": "0"});
        await box.put('active', false);
        await box.put('completed', true);
        await saveUserDataToFirestore();
      }catch (e){

      }finally{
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
      allowedExtensions: ['jpg','png', 'pdf'],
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
        body: Center(child: CircularProgressIndicator(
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
                MultiSelectDropdown(options: languageOptions, selectOption: "Select Languages",
                  textController: _languagesSpokenController, allSelected: allSelected),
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
                      activeColor: _hasProfessionalLiabilityInsurance ? Colors.lightBlue : Colors.grey,
                      checkColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(5.0),
                        side: BorderSide(
                          color: _hasProfessionalLiabilityInsurance ? Colors.lightBlue : Colors.grey,
                        ),
                      ),
                    ),
                    const Expanded(
                        child:Text("Do you have Professional Liability Insurance?",
                          softWrap: true,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        )
                    ),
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
                      activeColor: _agreedToTerms ? Colors.lightBlue : Colors.grey,
                      checkColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(5.0),
                        side: BorderSide(
                          color: _agreedToTerms ? Colors.lightBlue : Colors.grey,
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
                const SizedBox(height: 16),
                MyButton(
                  btnName: "Submit",
                    isLoading:_isLoading,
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
