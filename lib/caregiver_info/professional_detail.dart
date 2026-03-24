import 'dart:io';

import 'package:caremate/caregiver_info/_responsive_form.dart';
import 'package:caremate/caregiver_info/availability.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

class ProfessionalDetailsPage extends StatefulWidget {
  final String userUid;
  const ProfessionalDetailsPage({super.key, required this.userUid});

  @override
  State<ProfessionalDetailsPage> createState() => _ProfessionalDetailsPageState();
}

class _ProfessionalDetailsPageState extends State<ProfessionalDetailsPage> {
  final _formKey = GlobalKey<FormState>();
  final _experienceController = TextEditingController();

  List<Map<String, String>> allSkills = [];
  List<Map<String, String>> selectedSkills = [];

  String _qualificationFilePath = '';
  String _additionalCertificateFilePath = '';
  String? _selectedSkillId;

  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  @override
  void dispose() {
    _experienceController.dispose();
    super.dispose();
  }

  Future<void> _initialize() async {
    await Future.wait([
      _loadUserData(),
      _fetchSkills(),
    ]);

    if (!mounted) return;
    setState(() => _isLoading = false);
  }

  Future<void> _loadUserData() async {
    final box = await Hive.openBox('userData_${widget.userUid}');
    final raw = box.get('userProfessional', defaultValue: <String, dynamic>{});
    final userData = Map<String, dynamic>.from(raw);

    if (!mounted || userData.isEmpty) return;

    final savedSkills = (userData['skill'] as List?)
        ?.map((e) => Map<String, String>.from(Map<String, dynamic>.from(e)))
        .toList() ??
        <Map<String, String>>[];

    setState(() {
      _qualificationFilePath = (userData['qualificationFilePath'] ?? '').toString();
      _additionalCertificateFilePath = (userData['uploadedFilePath'] ?? '').toString();
      _experienceController.text = (userData['experience'] ?? '').toString();
      selectedSkills = savedSkills;
    });
  }

  Future<void> _fetchSkills() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('specialized_skills')
          .orderBy('name')
          .get();

      final fetched = snapshot.docs
          .map(
            (doc) => <String, String>{
          'id': doc.id,
          'name': (doc.data()['name'] ?? '').toString(),
        },
      )
          .where((skill) => (skill['name'] ?? '').trim().isNotEmpty)
          .toList();

      if (!mounted) return;

      setState(() {
        allSkills = fetched;
      });

      _syncSkills();
    } catch (_) {
      if (!mounted) return;
      showAppMessage(
        context,
        'Could not load specialized skills right now.',
        error: true,
      );
    }
  }

  void _syncSkills() {
    final selectedIds = selectedSkills.map((e) => e['id']).toSet();

    setState(() {
      allSkills = allSkills
          .where((skill) => !selectedIds.contains(skill['id']))
          .toList()
        ..sort((a, b) => (a['name'] ?? '').compareTo(b['name'] ?? ''));

      if (_selectedSkillId != null &&
          allSkills.every((skill) => skill['id'] != _selectedSkillId)) {
        _selectedSkillId = null;
      }
    });
  }

  Future<void> _pickFile({required bool primary}) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['jpg', 'jpeg', 'png', 'pdf'],
    );

    if (result == null || result.files.single.path == null) return;

    final file = File(result.files.single.path!);
    final fileSize = await file.length();

    if (fileSize > 500 * 1024) {
      if (!mounted) return;
      showAppMessage(context, 'File size must not exceed 500KB.', error: true);
      return;
    }

    setState(() {
      if (primary) {
        _qualificationFilePath = file.path;
      } else {
        _additionalCertificateFilePath = file.path;
      }
    });
  }

  void _addSelectedSkill() {
    if (_selectedSkillId == null) return;

    final skill = allSkills.cast<Map<String, String>?>().firstWhere(
          (item) => item?['id'] == _selectedSkillId,
      orElse: () => null,
    );

    if (skill == null) return;

    setState(() {
      selectedSkills.add({
        'id': skill['id'] ?? '',
        'name': skill['name'] ?? '',
      });

      allSkills.removeWhere((item) => item['id'] == skill['id']);
      _selectedSkillId = null;
    });
  }

  void _removeSkill(Map<String, String> skill) {
    setState(() {
      selectedSkills.removeWhere((item) => item['id'] == skill['id']);

      allSkills.add(skill);
      allSkills.sort((a, b) => (a['name'] ?? '').compareTo(b['name'] ?? ''));

      if (_selectedSkillId == null) {
        _selectedSkillId = null;
      }
    });
  }

  Future<void> _moveNext() async {
    final form = _formKey.currentState;
    if (form == null) {
      showAppMessage(context, 'Form is not ready.', error: true);
      return;
    }

    if (!form.validate()) return;

    if (_qualificationFilePath.isEmpty) {
      showAppMessage(context, 'Please upload your main qualification file.', error: true);
      return;
    }

    if (selectedSkills.isEmpty) {
      showAppMessage(context, 'Please add at least one specialized skill.', error: true);
      return;
    }

    setState(() => _isSaving = true);

    try {
      final box = await Hive.openBox('userData_${widget.userUid}');
      await box.put('userProfessional', <String, dynamic>{
        'qualificationFilePath': _qualificationFilePath,
        'experience': _experienceController.text.trim(),
        'skill': selectedSkills,
        'uploadedFilePath': _additionalCertificateFilePath,
      });

      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => AvailabilityPage(userUid: widget.userUid),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  String _fileNameFromPath(String path) {
    if (path.isEmpty) return '';
    return path.split(Platform.pathSeparator).last;
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveFormScaffold(
      title: 'Professional details',
      step: 2,
      totalSteps: 8,
      subtitle:
      'Show your work history, training and care specializations in a cleaner, easier-to-complete format.',
      isLoading: _isLoading,
      children: [
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              sectionTitle(
                'Qualifications & experience',
                subtitle:
                'Upload your credentials and tell families about your experience level.',
                icon: Icons.workspace_premium_outlined,
              ),
              responsiveRow(
                context,
                [
                  FileUploadTile(
                    title: 'Primary qualification',
                    filePath: _qualificationFilePath,
                    helper: 'Tap to upload a JPG, PNG or PDF certificate up to 500KB.',
                    required: true,
                    onTap: () => _pickFile(primary: true),
                  ),
                  FileUploadTile(
                    title: 'Additional license or certificate',
                    filePath: _additionalCertificateFilePath,
                    helper: 'Optional extra supporting document.',
                    onTap: () => _pickFile(primary: false),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _experienceController,
                maxLines: 4,
                decoration: appInputDecoration(
                  context,
                  'Experience summary',
                  hint:
                  'Example: 4 years caring for elderly clients and children with special support needs.',
                  prefixIcon: const Padding(
                    padding: EdgeInsets.only(bottom: 52),
                    child: Icon(Icons.work_history_outlined),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please describe your experience';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              sectionTitle(
                'Specialized skills',
                subtitle: 'Add the skills that best describe your caregiving strengths.',
                icon: Icons.auto_awesome_mosaic_outlined,
              ),
              responsiveRow(
                context,
                [
                  Theme(
                    data: Theme.of(context).copyWith(
                      canvasColor: Colors.white,
                    ),
                    child: DropdownButtonFormField<String>(
                      value: _selectedSkillId,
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
                        'Choose a skill',
                        prefixIcon: const Icon(
                          Icons.list_alt_rounded,
                          color: Colors.black,
                        ),
                      ),
                      selectedItemBuilder: (context) {
                        return allSkills.map((skill) {
                          return Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              skill['name'] ?? '',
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
                      items: allSkills.map((skill) {
                        return DropdownMenuItem<String>(
                          value: skill['id'],
                          child: Text(
                            skill['name'] ?? '',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.black,
                              fontSize: 14,
                            ),
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedSkillId = value;
                        });
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.bottomCenter,
                child: SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _selectedSkillId == null ? null : _addSelectedSkill,
                    icon: Icon(
                      Icons.add_rounded,
                      color: _selectedSkillId == null ? Colors.grey : Colors.black,
                    ),
                    label: Text(
                      'Add skill',
                      style: TextStyle(
                        color: _selectedSkillId == null ? Colors.grey : Colors.black,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(54),
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.black,
                      disabledBackgroundColor: const Color(0xFFF3F4F6),
                      disabledForegroundColor: Colors.grey,
                      side: BorderSide(
                        color: _selectedSkillId == null
                            ? Colors.grey.shade300
                            : Colors.black,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),

              if (selectedSkills.isNotEmpty) ...[
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: selectedSkills.map((skill) {
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(color: const Color(0xFFE5E7EB)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            skill['name'] ?? '',
                            style: const TextStyle(
                              color: Colors.black87,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(width: 8),
                          InkWell(
                            onTap: () => _removeSkill(skill),
                            borderRadius: BorderRadius.circular(20),
                            child: const Padding(
                              padding: EdgeInsets.all(2),
                              child: Icon(
                                Icons.close_rounded,
                                size: 18,
                                color: Colors.redAccent,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 8),
              ],

              if (_qualificationFilePath.isNotEmpty) ...[
                Text(
                  'Selected qualification: ${_fileNameFromPath(_qualificationFilePath)}',
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.black87,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 6),
              ],

              if (_additionalCertificateFilePath.isNotEmpty) ...[
                Text(
                  'Additional file: ${_fileNameFromPath(_additionalCertificateFilePath)}',
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(height: 10),
              ],

              const SizedBox(height: 28),
              AppPrimaryButton(
                text: _isSaving ? 'Saving...' : 'Save and continue',
                onPressed: _isSaving ? null : _moveNext,
              ),
            ],
          ),
        ),
      ],
    );
  }
}