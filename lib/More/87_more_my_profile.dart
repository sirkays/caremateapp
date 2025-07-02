import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:caremate/Constance/constance.dart';
import 'package:caremate/Constance/theme.dart';
import 'package:caremate/Widget/textfields.dart';
import 'package:caremate/auth/auth_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

class MoreMyProfileScreen extends StatefulWidget {
  const MoreMyProfileScreen({super.key});

  @override
  State<MoreMyProfileScreen> createState() => _MoreMyProfileScreenState();
}

class _MoreMyProfileScreenState extends State<MoreMyProfileScreen> {
  File? _pickedImage;
  String? _profileImageUrl;
  final AuthService _authService = AuthService();
  final ImagePicker _picker = ImagePicker();
  final Map<String, String> _profileImageCache = {};

  @override
  void initState() {
    super.initState();
    _loadProfileImage();
  }

  Future<void> _loadProfileImage() async {
    final url = await _authService.loadProfileImage();
    setState(() {
      _profileImageUrl = url;
      if (url != null) {
        _profileImageCache['current_user'] = url;
      }
    });
  }

  Future<Map<String, dynamic>> _getUserDetail() async {
    User? user = FirebaseAuth.instance.currentUser;
    String? currentUserId = user?.uid;

    if (currentUserId == null) {
      return {};
    }

    DocumentSnapshot doc = await FirebaseFirestore.instance
        .collection('Users')
        .doc(currentUserId)
        .get();

    return doc.data() as Map<String, dynamic>? ?? {};
  }

  Future<void> _updateField(String field, String newValue) async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    await FirebaseFirestore.instance
        .collection('Users')
        .doc(user.uid)
        .update({field: newValue});

    setState(() {}); // Refresh UI after update
  }

  void _showEditDialog(String field, String currentValue) {
    TextEditingController controller = TextEditingController(text: currentValue);
    bool isLoading = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text("Update"),
          content: MyTextCustomField(
            controller: controller,
            click: () {},
            height: 100,
            maxLines: 10,
            labelText: 'Enter new $field',
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please fill in the field.';
              }
              return null;
            },
          ),
          actions: [
            TextButton(
              onPressed: isLoading ? null : () => Navigator.pop(context),
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: isLoading
                  ? null
                  : () async {
                String newValue = controller.text.trim();
                if (newValue.isNotEmpty) {
                  setState(() => isLoading = true);
                  await _updateField(field, newValue);
                  if (context.mounted) Navigator.pop(context);
                }
              },
              style: TextButton.styleFrom(foregroundColor: Colors.lightBlue),
              child: isLoading
                  ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.lightBlue,
                ),
              )
                  : const Text("Update"),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickAndUploadImage() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    // Pick from gallery
    final XFile? picked = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 600,
      imageQuality: 85,
    );
    if (picked == null) return;

    setState(() => _pickedImage = File(picked.path));

    // Upload to Firebase Storage
    final storageRef = FirebaseStorage.instance
        .ref()
        .child('profile_images')
        .child('${user.uid}.jpg');

    final uploadTask = await storageRef.putFile(_pickedImage!);
    final downloadUrl = await uploadTask.ref.getDownloadURL();

    // Save URL in Firestore
    await FirebaseFirestore.instance
        .collection('Users')
        .doc(user.uid)
        .update({'profileImageUrl': downloadUrl});

    // Update UI and cache
    setState(() {
      _profileImageUrl = downloadUrl;
      _profileImageCache['current_user'] = downloadUrl;
    });
  }

  Widget _buildProfileImage() {
    return SizedBox(
      width: 60,
      height: 60,
      child: ClipOval(
        child: _pickedImage != null
            ? Image.file(
          _pickedImage!,
          fit: BoxFit.cover,
        )
            : _profileImageUrl != null
            ? CachedNetworkImage(
          imageUrl: _profileImageUrl!,
          fit: BoxFit.cover,
          placeholder: (context, url) => Shimmer.fromColors(
            baseColor: Colors.grey[300]!,
            highlightColor: Colors.grey[100]!,
            child: Container(
              color: Colors.grey[300],
            ),
          ),
          errorWidget: (context, url, error) => Image.asset(
            ConstanceData.b26,
            fit: BoxFit.cover,
          ),
        )
            : Image.asset(
          ConstanceData.b26,
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: MediaQuery.of(context).padding.top + 20,
          bottom: MediaQuery.of(context).padding.bottom + 16,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top bar
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                InkWell(
                  onTap: () => Navigator.pop(context),
                  child: Image.asset(
                    AppTheme.isLightTheme
                        ? ConstanceData.h31
                        : ConstanceData.dh31,
                    height: 25,
                  ),
                ),
              ],
            ),
            // Title
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "Profile",
                  style: Theme.of(context)
                      .textTheme
                      .displayLarge!
                      .copyWith(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 30),
            // Profile details
            Expanded(
              child: FutureBuilder<Map<String, dynamic>>(
                future: _getUserDetail(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting &&
                      !snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (snapshot.hasError) {
                    return const Center(child: Text("Error loading profile"));
                  } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Center(child: Text("No user data found"));
                  }

                  var userData = snapshot.data!;
                  String fullName = userData['fullName'] ?? "None";
                  String email = userData['email'] ?? "None";
                  String homeAddress = userData['homeAddress'] ?? "None";
                  String phoneNumber = userData['phoneNumber'] ?? "None";

                  return ListView(
                    padding: EdgeInsets.zero,
                    children: [
                      const SizedBox(height: 20),
                      // Profile image with edit icon
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Stack(
                            alignment: Alignment.bottomRight,
                            children: [
                              _buildProfileImage(),
                              Positioned(
                                right: 0,
                                bottom: 0,
                                child: InkWell(
                                  onTap: _pickAndUploadImage,
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: const BoxDecoration(
                                      color: Colors.white,
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black26,
                                          blurRadius: 2,
                                        ),
                                      ],
                                    ),
                                    child: const Icon(
                                      Icons.edit,
                                      size: 18,
                                      color: Colors.blueAccent,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 40),
                      com("Full Name", fullName, "fullName"),
                      const SizedBox(height: 30),
                      com("Email", email, "email"),
                      const SizedBox(height: 30),
                      com("Phone Number", phoneNumber, "phoneNumber"),
                      const SizedBox(height: 30),
                      com("Home Address", homeAddress, "homeAddress"),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget com(String label, String value, String field) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context)
                    .textTheme
                    .displayLarge!
                    .copyWith(
                  fontSize: 12,
                  color: Theme.of(context).disabledColor,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                value,
                style: Theme.of(context)
                    .textTheme
                    .displayLarge!
                    .copyWith(fontSize: 14, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
        IconButton(
          icon: const Icon(Icons.edit, size: 20, color: Colors.grey),
          onPressed: () => _showEditDialog(field, value),
        ),
      ],
    );
  }
}