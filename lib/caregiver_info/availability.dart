import 'package:caremate/caregiver_info/_responsive_form.dart';
import 'package:caremate/caregiver_info/background_check.dart';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

class AvailabilityPage extends StatefulWidget {
  final String userUid;
  const AvailabilityPage({super.key, required this.userUid});

  @override
  State<AvailabilityPage> createState() => _AvailabilityPageState();
}

class _AvailabilityPageState extends State<AvailabilityPage> {
  final _formKey = GlobalKey<FormState>();
  final _locationPreferenceController = TextEditingController();

  TimeOfDay? _startTime;
  TimeOfDay? _endTime;
  bool _travelWillingness = false;
  bool _isLoading = true;
  bool _isSaving = false;

  final List<String> _locationOptions = const [
    'Nearby',
    'Within City',
    'Anywhere',
  ];

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  @override
  void dispose() {
    _locationPreferenceController.dispose();
    super.dispose();
  }

  Future<void> _loadUserData() async {
    final box = await Hive.openBox('userData_${widget.userUid}');
    final userData = Map<String, dynamic>.from(
      box.get('availabilityData', defaultValue: <String, dynamic>{}),
    );

    if (!mounted) return;

    setState(() {
      if (userData['workingHours'] is Map) {
        final workingHours =
        Map<String, dynamic>.from(userData['workingHours'] as Map);

        final start = (workingHours['start_time'] ?? '').toString();
        final end = (workingHours['end_time'] ?? '').toString();

        if (start.contains(':')) {
          final parts = start.split(':');
          _startTime = TimeOfDay(
            hour: int.tryParse(parts.first) ?? 9,
            minute: int.tryParse(parts.length > 1 ? parts[1] : '0') ?? 0,
          );
        }

        if (end.contains(':')) {
          final parts = end.split(':');
          _endTime = TimeOfDay(
            hour: int.tryParse(parts.first) ?? 17,
            minute: int.tryParse(parts.length > 1 ? parts[1] : '0') ?? 0,
          );
        }
      }

      final savedLocation = (userData['locationPreferences'] ?? '').toString();
      _locationPreferenceController.text =
      _locationOptions.contains(savedLocation) ? savedLocation : '';

      _travelWillingness = userData['travelWillingness'].toString() == 'true';
      _isLoading = false;
    });
  }

  Future<void> _pickTime({required bool isStart}) async {
    final initial = isStart
        ? (_startTime ?? const TimeOfDay(hour: 9, minute: 0))
        : (_endTime ?? const TimeOfDay(hour: 17, minute: 0));

    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF53C4FE),
              onPrimary: Colors.black, // text on selected chip/circle
              surface: Colors.white,
              onSurface: Colors.black, // general dialog text
            ),
            timePickerTheme: TimePickerThemeData(
              backgroundColor: Colors.white,
              hourMinuteColor: const Color(0xFFF3F4F6),
              hourMinuteTextColor: Colors.black,
              dayPeriodColor: const Color(0xFFF3F4F6),
              dayPeriodTextColor: Colors.black,
              dialBackgroundColor: const Color(0xFFF8FAFC),
              dialHandColor: const Color(0xFF53C4FE),
              dialTextColor: Colors.black,

              // selected hour/minute text
              hourMinuteTextStyle: const TextStyle(
                color: Colors.black,
                fontSize: 32,
                fontWeight: FontWeight.w700,
              ),

              helpTextStyle: const TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.w600,
              ),
              entryModeIconColor: Colors.black,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
            ),
          ),
          child: MediaQuery(
            data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: false),
            child: child ?? const SizedBox.shrink(),
          ),
        );
      },
    );

    if (picked == null) return;

    setState(() {
      if (isStart) {
        _startTime = picked;
      } else {
        _endTime = picked;
      }
    });
  }

  String _formatTime(TimeOfDay? time) {
    if (time == null) return 'Select time';
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour:${time.minute.toString().padLeft(2, '0')} $period';
  }

  Future<void> _saveAvailabilityData() async {
    final form = _formKey.currentState;
    if (form == null) {
      showAppMessage(context, 'Form is not ready.', error: true);
      return;
    }

    if (!form.validate()) return;

    if (_startTime == null || _endTime == null) {
      showAppMessage(
        context,
        'Please select your working start and end time.',
        error: true,
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      final box = await Hive.openBox('userData_${widget.userUid}');
      await box.put('availabilityData', <String, dynamic>{
        'workingHours': {
          'start_time': '${_startTime!.hour}:${_startTime!.minute.toString().padLeft(2, '0')}',
          'end_time': '${_endTime!.hour}:${_endTime!.minute.toString().padLeft(2, '0')}',
        },
        'locationPreferences': _locationPreferenceController.text.trim(),
        'travelWillingness': _travelWillingness.toString(),
      });

      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => BackgroundChecksPage(userUid: widget.userUid),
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
      title: 'Availability',
      step: 3,
      totalSteps: 8,
      subtitle:
      'Set your preferred schedule, service area and travel flexibility in a mobile-friendly layout.',
      isLoading: _isLoading,
      children: [
        sectionTitle(
          'Working schedule',
          subtitle:
          'Families can match you faster when your time windows are clear.',
          icon: Icons.schedule_rounded,
        ),
        Form(
          key: _formKey,
          child: Column(
            children: [
              responsiveRow(
                context,
                [
                  _TimePickerCard(
                    label: 'Start time',
                    value: _formatTime(_startTime),
                    onTap: () => _pickTime(isStart: true),
                  ),
                  _TimePickerCard(
                    label: 'End time',
                    value: _formatTime(_endTime),
                    onTap: () => _pickTime(isStart: false),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Theme(
                data: Theme.of(context).copyWith(
                  canvasColor: Colors.white,
                ),
                child: DropdownButtonFormField<String>(
                  value: _locationPreferenceController.text.isEmpty
                      ? null
                      : _locationPreferenceController.text,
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
                    'Location preference',
                    prefixIcon: const Icon(
                      Icons.location_on_outlined,
                      color: Colors.black,
                    ),
                  ),
                  selectedItemBuilder: (context) {
                    return _locationOptions.map((location) {
                      return Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          location,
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
                  items: _locationOptions.map((location) {
                    return DropdownMenuItem<String>(
                      value: location,
                      child: Text(
                        location,
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 14,
                        ),
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _locationPreferenceController.text = value ?? '';
                    });
                  },
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please select a location preference';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(height: 20),
              SwitchListTile.adaptive(
                value: _travelWillingness,
                onChanged: (value) =>
                    setState(() => _travelWillingness = value),
                contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                title: const Text(
                  'Willing to travel',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                  ),
                ),
                subtitle: const Text(
                  'Turn this on if you can commute beyond your immediate area.',
                  style: TextStyle(color: Colors.black87),
                ),
              ),
              const SizedBox(height: 24),
              AppPrimaryButton(
                text: 'Save and continue',
                onPressed: _isSaving ? null : _saveAvailabilityData,
                isLoading: _isSaving,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TimePickerCard extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback onTap;

  const _TimePickerCard({
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF53C4FE).withOpacity(0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.access_time_rounded,
                color: Color(0xFF53C4FE),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(color: Colors.grey.shade700),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}