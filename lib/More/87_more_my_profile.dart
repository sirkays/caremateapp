// ignore_for_file: prefer_const_constructors, prefer_const_literals_to_create_immutables

import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:caremate/Constance/constance.dart';
import 'package:caremate/Constance/theme.dart';
import 'package:caremate/auth/auth_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

// ─── Shimmer ──────────────────────────────────────────────────────────────────
class _Shimmer extends StatefulWidget {
  final double width;
  final double height;
  final double radius;
  final bool circle;
  const _Shimmer(
      {required this.width,
      required this.height,
      this.radius = 8,
      this.circle = false});

  @override
  State<_Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<_Shimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  late final Animation<double> _a;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1100))
      ..repeat(reverse: true);
    _a = Tween<double>(begin: 0.2, end: 0.8)
        .animate(CurvedAnimation(parent: _c, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = !AppTheme.isLightTheme;
    return AnimatedBuilder(
      animation: _a,
      builder: (_, __) => Opacity(
        opacity: _a.value,
        child: Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            color: isDark ? Colors.white12 : Colors.grey.shade300,
            shape: widget.circle ? BoxShape.circle : BoxShape.rectangle,
            borderRadius:
                widget.circle ? null : BorderRadius.circular(widget.radius),
          ),
        ),
      ),
    );
  }
}

// ─── Screen ───────────────────────────────────────────────────────────────────
class MoreMyProfileScreen extends StatefulWidget {
  const MoreMyProfileScreen({super.key});

  @override
  State<MoreMyProfileScreen> createState() => _MoreMyProfileScreenState();
}

class _MoreMyProfileScreenState extends State<MoreMyProfileScreen> {
  File? _pickedImage;
  String? _profileImageUrl;
  bool _uploadingImage = false;

  final AuthService _authService = AuthService();
  final ImagePicker _picker = ImagePicker();
  late Future<Map<String, dynamic>> _userFuture;

  @override
  void initState() {
    super.initState();
    _userFuture = _getUserDetail();
    _loadProfileImage();
  }

  Future<void> _loadProfileImage() async {
    final url = await _authService.loadProfileImage();
    if (mounted) setState(() => _profileImageUrl = url);
  }

  Future<Map<String, dynamic>> _getUserDetail() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return {};
    final doc =
        await FirebaseFirestore.instance.collection('Users').doc(uid).get();
    return doc.data() as Map<String, dynamic>? ?? {};
  }

  Future<void> _updateField(String field, String newValue) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    await FirebaseFirestore.instance
        .collection('Users')
        .doc(uid)
        .update({field: newValue});
    // Refresh the future so the UI rebuilds with new data
    if (mounted) setState(() => _userFuture = _getUserDetail());
  }

  Future<void> _pickAndUploadImage() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final XFile? picked = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 600,
      imageQuality: 85,
    );
    if (picked == null) return;

    setState(() {
      _pickedImage = File(picked.path);
      _uploadingImage = true;
    });

    try {
      final ref = FirebaseStorage.instance
          .ref()
          .child('profile_images')
          .child('$uid.jpg');
      final task = await ref.putFile(_pickedImage!);
      final url = await task.ref.getDownloadURL();

      await FirebaseFirestore.instance
          .collection('Users')
          .doc(uid)
          .update({'profileImageUrl': url});

      if (mounted) setState(() => _profileImageUrl = url);
    } finally {
      if (mounted) setState(() => _uploadingImage = false);
    }
  }

// THE FIX: Removed BuildContext from here so it relies on the permanent State context
  void _showEditSheet(String label, String field, String current) {
    final controller = TextEditingController(text: current);
    final isDark = !AppTheme.isLightTheme;
    final primary = Theme.of(context).primaryColor;
    bool saving = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StatefulBuilder(
        // THE FIX: We named this 'bottomSheetContext' to be extremely clear what we are popping
        builder: (bottomSheetContext, setS) => Padding(
          padding: EdgeInsets.only(
              bottom: MediaQuery.of(bottomSheetContext).viewInsets.bottom),
          child: Container(
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius:
              const BorderRadius.vertical(top: Radius.circular(28)),
            ),
            padding: EdgeInsets.fromLTRB(
                24, 20, 24, MediaQuery.of(context).padding.bottom + 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Handle
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 20),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Text('Edit $label',
                    style: Theme.of(context)
                        .textTheme
                        .displayLarge!
                        .copyWith(fontSize: 17, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                Container(
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white10 : Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                        color: isDark ? Colors.white12 : Colors.grey.shade200),
                  ),
                  child: TextField(
                    controller: controller,
                    autofocus: true,
                    style: Theme.of(context)
                        .textTheme
                        .displayLarge!
                        .copyWith(fontSize: 14),
                    decoration: InputDecoration(
                      hintText: 'Enter $label',
                      hintStyle: TextStyle(
                          color: Theme.of(context).disabledColor, fontSize: 13),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.all(16),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(bottomSheetContext),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Theme.of(context).disabledColor,
                          side: BorderSide(color: Colors.grey.shade300),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: const Text('Cancel',
                            style: TextStyle(fontWeight: FontWeight.w600)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: saving
                            ? null
                            : () async {
                          final val = controller.text.trim();
                          if (val.isEmpty) return;

                          // 1. Start loading spinner
                          setS(() => saving = true);

                          try {
                            // 2. Update DB
                            await _updateField(field, val);

                            if (!mounted) return;

                            // 3. FIRST, Close the bottom sheet safely
                            Navigator.pop(bottomSheetContext);

                            // 4. SECOND, Show the success message using the permanent screen context
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                    '$label updated successfully!',
                                    style: const TextStyle(
                                        color: Colors.white)),
                                backgroundColor: Colors.green,
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(
                                    borderRadius:
                                    BorderRadius.circular(10)),
                              ),
                            );
                          } catch (e) {
                            if (!mounted) return;

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Failed to update $label.',
                                    style: const TextStyle(
                                        color: Colors.white)),
                                backgroundColor: Colors.red,
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(
                                    borderRadius:
                                    BorderRadius.circular(10)),
                              ),
                            );

                            setS(() => saving = false);
                          }
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: primary,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: saving
                            ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                                color: Colors.white, strokeWidth: 2.5))
                            : const Text('Save',
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 14)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Build ──────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final isDark = !AppTheme.isLightTheme;
    final primary = Theme.of(context).primaryColor;
    final safePad = MediaQuery.of(context).padding;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // ── App bar ──────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Row(
                children: [
                  InkWell(
                    onTap: () => Navigator.pop(context),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: isDark ? Colors.white10 : Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Image.asset(
                        AppTheme.isLightTheme
                            ? ConstanceData.h31
                            : ConstanceData.dh31,
                        height: 18,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text('My Profile',
                      style: Theme.of(context)
                          .textTheme
                          .displayLarge!
                          .copyWith(fontSize: 16, fontWeight: FontWeight.bold)),
                  const Spacer(),
                  const SizedBox(width: 38),
                ],
              ),
            ),

            // ── Content ──────────────────────────────────────────
            Expanded(
              child: FutureBuilder<Map<String, dynamic>>(
                future: _userFuture,
                builder: (context, snap) {
                  final loading =
                      snap.connectionState == ConnectionState.waiting &&
                          !snap.hasData;

                  final data = snap.data ?? {};
                  final fullName = data['fullName'] ?? '';
                  final email = data['email'] ?? '';
                  final phone = data['phoneNumber'] ?? '';
                  final address = data['homeAddress'] ?? '';

                  return SingleChildScrollView(
                    padding:
                        EdgeInsets.fromLTRB(16, 8, 16, safePad.bottom + 32),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 560),
                        child: Column(
                          children: [
                            const SizedBox(height: 12),

                            // ── Avatar ──────────────────────────
                            _AvatarEditor(
                              pickedImage: _pickedImage,
                              profileImageUrl: _profileImageUrl,
                              uploading: _uploadingImage,
                              primary: primary,
                              onTap: _pickAndUploadImage,
                            ),

                            const SizedBox(height: 10),

                            // Name below avatar
                            if (loading)
                              _Shimmer(width: 140, height: 16, radius: 8)
                            else
                              Text(
                                fullName.isNotEmpty ? fullName : 'Your Name',
                                style: Theme.of(context)
                                    .textTheme
                                    .displayLarge!
                                    .copyWith(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold),
                              ),
                            const SizedBox(height: 4),
                            if (loading)
                              _Shimmer(width: 180, height: 12, radius: 6)
                            else
                              Text(email,
                                  style: Theme.of(context)
                                      .textTheme
                                      .displayLarge!
                                      .copyWith(
                                          fontSize: 13,
                                          color:
                                              Theme.of(context).disabledColor)),

                            const SizedBox(height: 32),

                            // ── Info card ────────────────────────
                            if (loading)
                              _SkeletonInfoCard(isDark: isDark)
                            else
                              _InfoCard(
                                isDark: isDark,
                                fields: [
                                  _FieldData(
                                    label: 'Full Name',
                                    value: fullName,
                                    field: 'fullName',
                                    icon: Icons.person_outline_rounded,
                                  ),
                                  _FieldData(
                                    label: 'Email Address',
                                    value: email,
                                    field: 'email',
                                    icon: Icons.email_outlined,
                                  ),
                                  _FieldData(
                                    label: 'Phone Number',
                                    value: phone,
                                    field: 'phoneNumber',
                                    icon: Icons.phone_outlined,
                                  ),
                                  _FieldData(
                                    label: 'Home Address',
                                    value: address,
                                    field: 'homeAddress',
                                    icon: Icons.home_outlined,
                                    isLast: true,
                                  ),
                                ],
                                onEdit: (f) => _showEditSheet(f.label, f.field, f.value),
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Avatar editor ────────────────────────────────────────────────────────────
class _AvatarEditor extends StatelessWidget {
  final File? pickedImage;
  final String? profileImageUrl;
  final bool uploading;
  final Color primary;
  final VoidCallback onTap;

  const _AvatarEditor({
    required this.pickedImage,
    required this.profileImageUrl,
    required this.uploading,
    required this.primary,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Avatar
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: primary.withOpacity(0.3), width: 3),
            ),
            child: ClipOval(
              child: pickedImage != null
                  ? Image.file(pickedImage!, fit: BoxFit.cover)
                  : profileImageUrl?.isNotEmpty == true
                      ? CachedNetworkImage(
                          imageUrl: profileImageUrl!,
                          fit: BoxFit.cover,
                          placeholder: (_, __) =>
                              _Shimmer(width: 100, height: 100, circle: true),
                          errorWidget: (_, __, ___) =>
                              Image.asset(ConstanceData.b26, fit: BoxFit.cover),
                        )
                      : Image.asset(ConstanceData.b26, fit: BoxFit.cover),
            ),
          ),

          // Upload overlay
          if (uploading)
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.black.withOpacity(0.45),
              ),
              child: const Center(
                child: CircularProgressIndicator(
                    color: Colors.white, strokeWidth: 2.5),
              ),
            ),

          // Camera badge
          if (!uploading)
            Positioned(
              bottom: 2,
              right: 2,
              child: Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: primary,
                  shape: BoxShape.circle,
                  border: Border.all(
                      color: Theme.of(context).scaffoldBackgroundColor,
                      width: 2),
                ),
                child: const Icon(Icons.camera_alt_rounded,
                    color: Colors.white, size: 15),
              ),
            ),
        ],
      ),
    );
  }
}

// ─── Field data model ─────────────────────────────────────────────────────────
class _FieldData {
  final String label;
  final String value;
  final String field;
  final IconData icon;
  final bool isLast;
  const _FieldData({
    required this.label,
    required this.value,
    required this.field,
    required this.icon,
    this.isLast = false,
  });
}

// ─── Info card ────────────────────────────────────────────────────────────────
class _InfoCard extends StatelessWidget {
  final bool isDark;
  final List<_FieldData> fields;
  final void Function(_FieldData) onEdit;

  const _InfoCard({
    required this.isDark,
    required this.fields,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.transparent : Colors.black.withOpacity(0.06),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: fields
            .map((f) => _FieldRow(
                  data: f,
                  isDark: isDark,
                  onEdit: () => onEdit(f),
                ))
            .toList(),
      ),
    );
  }
}

class _FieldRow extends StatelessWidget {
  final _FieldData data;
  final bool isDark;
  final VoidCallback onEdit;

  const _FieldRow({
    required this.data,
    required this.isDark,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).primaryColor;

    return Column(
      children: [
        InkWell(
          onTap: onEdit,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            child: Row(
              children: [
                // Icon badge
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(data.icon, color: primary, size: 18),
                ),
                const SizedBox(width: 14),

                // Label + value
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(data.label,
                          style: Theme.of(context)
                              .textTheme
                              .displayLarge!
                              .copyWith(
                                  fontSize: 11,
                                  color: Theme.of(context).disabledColor)),
                      const SizedBox(height: 3),
                      Text(
                        data.value.isNotEmpty ? data.value : '—',
                        style: Theme.of(context)
                            .textTheme
                            .displayLarge!
                            .copyWith(
                                fontSize: 14, fontWeight: FontWeight.w600),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),

                // Edit icon
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white10 : Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.edit_rounded,
                      size: 15, color: Theme.of(context).disabledColor),
                ),
              ],
            ),
          ),
        ),
        if (!data.isLast)
          Divider(
            height: 1,
            indent: 70,
            endIndent: 18,
            color: isDark ? Colors.white10 : Colors.grey.shade100,
          ),
      ],
    );
  }
}

// ─── Skeleton info card ───────────────────────────────────────────────────────
class _SkeletonInfoCard extends StatelessWidget {
  final bool isDark;
  const _SkeletonInfoCard({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.transparent : Colors.black.withOpacity(0.06),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: List.generate(4, (i) {
          final isLast = i == 3;
          return Column(
            children: [
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
                child: Row(
                  children: [
                    _Shimmer(width: 38, height: 38, radius: 12),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _Shimmer(width: 70, height: 10, radius: 5),
                          const SizedBox(height: 6),
                          _Shimmer(width: 160, height: 14, radius: 6),
                        ],
                      ),
                    ),
                    _Shimmer(width: 32, height: 32, radius: 10),
                  ],
                ),
              ),
              if (!isLast)
                Divider(
                  height: 1,
                  indent: 70,
                  endIndent: 18,
                  color: isDark ? Colors.white10 : Colors.grey.shade100,
                ),
            ],
          );
        }),
      ),
    );
  }
}
