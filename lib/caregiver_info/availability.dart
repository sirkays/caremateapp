import 'package:caremate/Widget/buttons.dart';
import 'package:caremate/Widget/textfields.dart';
import 'package:caremate/caregiver_info/background_check.dart';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

class AvailabilityPage extends StatefulWidget {
  final String userUid;
  const AvailabilityPage({
    super.key,
    required this.userUid
  });

  @override
  State<AvailabilityPage> createState() => _AvailabilityPageState();
}

class _AvailabilityPageState extends State<AvailabilityPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _locationPreferenceController = TextEditingController();
  TimeOfDay? _startTime;
  TimeOfDay? _endTime;
  bool? _travelWillingness;
  bool _isLoading = true;
  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    var box = await Hive.openBox('userData_${widget.userUid}');
    final userData = Map<String, dynamic>.from(box.get('availabilityData', defaultValue: {}));
    if (userData.isNotEmpty) {
      setState(() {
        if (userData['workingHours'] != null) {
          final start = userData['workingHours']['start_time'];
          final end = userData['workingHours']['end_time'];
          _startTime = TimeOfDay(
            hour: int.parse(start.split(':')[0]),
            minute: int.parse(start.split(':')[1]),
          );
          _endTime = TimeOfDay(
            hour: int.parse(end.split(':')[0]),
            minute: int.parse(end.split(':')[1]),
          );
        }

        _locationPreferenceController.text = userData['locationPreferences'] ?? '';
        _travelWillingness = userData['travelWillingness'] == 'true';
        _isLoading = false;
      });
    }else{
      setState(() {
        _isLoading=false;
      });
    }
  }

  Future<void> saveAvailabilityData() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      var box = await Hive.openBox('userData_${widget.userUid}');
      Map<String, dynamic> availabilityData = {
        'workingHours': (_startTime != null && _endTime != null)
            ? {
          'start_time': '${_startTime!.hour}:${_startTime!.minute}',
          'end_time': '${_endTime!.hour}:${_endTime!.minute}'
        }
            : '',
        'locationPreferences': _locationPreferenceController.text,
        'travelWillingness': _travelWillingness.toString(),
      };
      await box.put('availabilityData', availabilityData);
      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => BackgroundChecksPage(userUid: widget.userUid),
          ),
        );
      }
    }
  }

  Future<void> _pickTimeRange(BuildContext context) async {
    final TimeOfDay? start = await showTimePicker(
      context: context,
      initialTime: _startTime ?? const TimeOfDay(hour: 9, minute: 0),
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(
              primary: Colors.lightBlue,
              onPrimary: Colors.white,
              surface: Colors.white70,
            ),
            timePickerTheme: TimePickerThemeData(
              dialBackgroundColor: Colors.lightBlue.shade50,
              hourMinuteTextColor: MaterialStateColor.resolveWith((states) =>
              states.contains(MaterialState.selected)
                  ? Colors.black
                  : Colors.black),
            ),
          ),
          child: child!,
        );
      },
    );

    if (start != null) {
      final TimeOfDay? end = await showTimePicker(
        context: context,
        initialTime: _endTime ?? const TimeOfDay(hour: 17, minute: 0),
        builder: (BuildContext context, Widget? child) {
          return Theme(
            data: ThemeData.light().copyWith(
              colorScheme: const ColorScheme.light(
                primary: Colors.lightBlue,
                onPrimary: Colors.white,
                surface: Colors.white70,
              ),
              timePickerTheme: TimePickerThemeData(
                dialBackgroundColor: Colors.lightBlue.shade50,
                hourMinuteTextColor: MaterialStateColor.resolveWith((states) =>
                states.contains(MaterialState.selected)
                    ? Colors.black
                    : Colors.black),
              ),
            ),
            child: child!,
          );
        },
      );

      if (end != null) {
        setState(() {
          _startTime = start;
          _endTime = end;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
        )),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('Availability'),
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
                  "Step 3 of 7",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                const Text(
                  "Provide details about your availability.",
                  style: TextStyle(fontSize: 14),
                ),
                const SizedBox(height: 20),

                FormField<TimeOfDay>(
                  validator: (value) {
                    if (_startTime == null || _endTime == null) {
                      return 'Please select working hours';
                    }
                    return null;
                  },
                  builder: (field) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GestureDetector(
                        onTap: () => _pickTimeRange(context),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                          decoration: BoxDecoration(
                            border: Border.all(
                                color: field.hasError ? Colors.red : Colors.grey
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            (_startTime != null && _endTime != null)
                                ? "${_startTime!.format(context)} - ${_endTime!.format(context)}"
                                : "Select Working Hours",
                            style: TextStyle(
                              color: (_startTime != null && _endTime != null)
                                  ? Colors.black
                                  : Colors.grey,
                            ),
                          ),
                        ),
                      ),
                      if (field.hasError)
                        Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Text(
                            field.errorText!,
                            style: TextStyle(color: Colors.red[700], fontSize: 12),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                FormField<String>(
                  initialValue: _locationPreferenceController.text.isEmpty ? 'none' : _locationPreferenceController.text,
                  validator: (value) {
                    if (value == null || value == 'none' || value.isEmpty) {
                      return 'Please select a location preference';
                    }
                    return null;
                  },
                  builder: (field) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      DropdownMenu(
                        controller: _locationPreferenceController,
                        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                        width: MediaQuery.of(context).size.width - 30,
                        initialSelection: field.value,
                        dropdownMenuEntries: const [
                          DropdownMenuEntry(value: "none", label: 'Select Location'),
                          DropdownMenuEntry(value: "Nearby", label: 'Nearby'),
                          DropdownMenuEntry(value: "Within City", label: 'Within City'),
                          DropdownMenuEntry(value: "Anywhere", label: 'Anywhere'),
                        ],
                        onSelected: (value) {
                          field.didChange(value);
                        },
                      ),
                      if (field.hasError)
                        Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Text(
                            field.errorText!,
                            style: TextStyle(color: Colors.red[700], fontSize: 12),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                FormField<bool>(
                  initialValue: _travelWillingness ?? false,
                  validator: (value) {
                    if (value != true) {
                      return 'Travel willingness is required';
                    }
                    return null;
                  },
                  builder: (field) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Checkbox(
                            value: field.value,
                            activeColor: const Color(0xFF53C4FE),
                            onChanged: (val) {
                              field.didChange(val);
                              setState(() => _travelWillingness = val);
                            },
                          ),
                          const Text('Willing to Travel'),
                        ],
                      ),
                      if (field.hasError)
                        Padding(
                          padding: const EdgeInsets.only(top: 4.0),
                          child: Text(
                            field.errorText!,
                            style: TextStyle(color: Colors.red[700], fontSize: 12),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: saveAvailabilityData,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF53C4FE),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'Next',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
